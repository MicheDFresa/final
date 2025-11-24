-module(tacky_lower).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/tacky_lower.gleam").
-export([lower_program/1]).
-export_type([lower_result/0]).

-type lower_result() :: {result, list(tacky:instr()), integer()}.

-file("src/tacky_lower.gleam", 9).
-spec fresh_tmp(integer()) -> binary().
fresh_tmp(N) ->
    <<"t"/utf8, (erlang:integer_to_binary(N))/binary>>.

-file("src/tacky_lower.gleam", 83).
-spec lower_expression(ast:expression(), integer()) -> lower_result().
lower_expression(E, Next_tmp) ->
    case E of
        {constant, I} ->
            {result,
                [{move,
                        {imm, I},
                        {reg,
                            <<"r"/utf8,
                                (erlang:integer_to_binary(Next_tmp))/binary>>}}],
                Next_tmp + 1};

        {unary, Op, Inner} ->
            case Inner of
                {constant, I@1} ->
                    V = case Op of
                        negate ->
                            - I@1;

                        complement ->
                            - I@1 - 1
                    end,
                    {result,
                        [{move,
                                {imm, V},
                                {reg,
                                    <<"r"/utf8,
                                        (erlang:integer_to_binary(Next_tmp))/binary>>}}],
                        Next_tmp + 1};

                _ ->
                    case lower_expression(Inner, Next_tmp) of
                        {result, Inner_instrs, Next1} ->
                            Dst = {reg,
                                <<"r"/utf8,
                                    (erlang:integer_to_binary(Next1))/binary>>},
                            Op_instr = case Op of
                                negate ->
                                    {neg,
                                        {reg,
                                            <<"r"/utf8,
                                                (erlang:integer_to_binary(
                                                    Next1 - 1
                                                ))/binary>>},
                                        Dst};

                                complement ->
                                    {neg,
                                        {reg,
                                            <<"r"/utf8,
                                                (erlang:integer_to_binary(
                                                    Next1 - 1
                                                ))/binary>>},
                                        Dst}
                            end,
                            {result,
                                lists:append(Inner_instrs, [Op_instr]),
                                Next1 + 1}
                    end
            end
    end.

-file("src/tacky_lower.gleam", 36).
-spec lower_return(ast:expression(), integer()) -> lower_result().
lower_return(Expr, Next_tmp) ->
    case Expr of
        {constant, I} ->
            {result,
                [{move, {imm, I}, {reg, <<"ret"/utf8>>}},
                    {jump, <<"exit"/utf8>>}],
                Next_tmp};

        {unary, Op, Inner} ->
            case Inner of
                {constant, I@1} ->
                    V = case Op of
                        negate ->
                            - I@1;

                        complement ->
                            - I@1 - 1
                    end,
                    {result,
                        [{move, {imm, V}, {reg, <<"ret"/utf8>>}},
                            {jump, <<"exit"/utf8>>}],
                        Next_tmp};

                _ ->
                    Tmp_name = fresh_tmp(Next_tmp),
                    case lower_expression(Inner, Next_tmp + 1) of
                        {result, Inner_instrs, Next1} ->
                            Op_instr = case Op of
                                negate ->
                                    {neg,
                                        {reg, Tmp_name},
                                        {reg, <<"ret"/utf8>>}};

                                complement ->
                                    {neg,
                                        {reg, Tmp_name},
                                        {reg, <<"ret"/utf8>>}}
                            end,
                            Extra = case Op of
                                complement ->
                                    [{sub,
                                            {imm, 1},
                                            {reg, <<"ret"/utf8>>},
                                            {reg, <<"ret"/utf8>>}}];

                                _ ->
                                    []
                            end,
                            Rest1 = lists:append([Op_instr], Extra),
                            Rest2 = lists:append(
                                Rest1,
                                [{jump, <<"exit"/utf8>>}]
                            ),
                            Full = lists:append(Inner_instrs, Rest2),
                            {result, Full, Next1}
                    end
            end
    end.

-file("src/tacky_lower.gleam", 30).
-spec lower_statement(ast:statement(), integer()) -> lower_result().
lower_statement(S, Next_tmp) ->
    case S of
        {return, Expr} ->
            lower_return(Expr, Next_tmp)
    end.

-file("src/tacky_lower.gleam", 13).
-spec lower_program(ast:program()) -> tacky:program().
lower_program(P) ->
    case P of
        {program, Func} ->
            case Func of
                {function, _, Body} ->
                    Res = lower_statement(Body, 0),
                    case Res of
                        {result, Instrs, _} ->
                            {program,
                                lists:append(
                                    [{label, <<"entry"/utf8>>}],
                                    Instrs
                                )}
                    end
            end
    end.
