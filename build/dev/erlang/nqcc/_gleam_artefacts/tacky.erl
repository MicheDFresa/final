-module(tacky).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/tacky.gleam").
-export([operand_to_string/1, instr_to_string/1, program_to_string/1, lower_program/1, to_assembly/2]).
-export_type([instr/0, operand/0, program/0, lower_result/0]).

-type instr() :: {move, operand(), operand()} |
    {add, operand(), operand(), operand()} |
    {sub, operand(), operand(), operand()} |
    {neg, operand(), operand()} |
    {label, binary()} |
    {jump, binary()}.

-type operand() :: {reg, binary()} | {imm, integer()}.

-type program() :: {program, list(instr())}.

-type lower_result() :: {result, list(instr()), integer()}.

-file("src/tacky.gleam", 25).
-spec operand_to_string(operand()) -> binary().
operand_to_string(Op) ->
    case Op of
        {reg, R} ->
            R;

        {imm, I} ->
            erlang:integer_to_binary(I)
    end.

-file("src/tacky.gleam", 32).
-spec instr_to_string(instr()) -> binary().
instr_to_string(I) ->
    case I of
        {move, Src, Dst} ->
            <<<<<<"mov "/utf8, (operand_to_string(Src))/binary>>/binary,
                    ", "/utf8>>/binary,
                (operand_to_string(Dst))/binary>>;

        {add, A, B, Dst@1} ->
            <<<<<<<<<<"add "/utf8, (operand_to_string(A))/binary>>/binary,
                            ", "/utf8>>/binary,
                        (operand_to_string(B))/binary>>/binary,
                    " -> "/utf8>>/binary,
                (operand_to_string(Dst@1))/binary>>;

        {sub, A@1, B@1, Dst@2} ->
            <<<<<<<<<<"sub "/utf8, (operand_to_string(A@1))/binary>>/binary,
                            ", "/utf8>>/binary,
                        (operand_to_string(B@1))/binary>>/binary,
                    " -> "/utf8>>/binary,
                (operand_to_string(Dst@2))/binary>>;

        {neg, Src@1, Dst@3} ->
            <<<<<<"neg "/utf8, (operand_to_string(Src@1))/binary>>/binary,
                    " -> "/utf8>>/binary,
                (operand_to_string(Dst@3))/binary>>;

        {label, Name} ->
            <<"label "/utf8, Name/binary>>;

        {jump, Name@1} ->
            <<"jump "/utf8, Name@1/binary>>
    end.

-file("src/tacky.gleam", 57).
-spec program_to_string(program()) -> binary().
program_to_string(P) ->
    case P of
        {program, Instrs} ->
            _pipe = Instrs,
            _pipe@1 = gleam@list:map(_pipe, fun instr_to_string/1),
            gleam@string:join(_pipe@1, <<"\n"/utf8>>)
    end.

-file("src/tacky.gleam", 71).
-spec fresh_tmp(integer()) -> binary().
fresh_tmp(N) ->
    <<"t"/utf8, (erlang:integer_to_binary(N))/binary>>.

-file("src/tacky.gleam", 140).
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

-file("src/tacky.gleam", 100).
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

-file("src/tacky.gleam", 94).
-spec lower_statement(ast:statement(), integer()) -> lower_result().
lower_statement(S, Next_tmp) ->
    case S of
        {return, Expr} ->
            lower_return(Expr, Next_tmp)
    end.

-file("src/tacky.gleam", 75).
-spec lower_program(ast:program()) -> program().
lower_program(P) ->
    case P of
        {program, Func} ->
            case Func of
                {function, _, Body} ->
                    Res = lower_statement(Body, 0),
                    case Res of
                        {result, Instrs, _} ->
                            With_entry = lists:append(
                                [{label, <<"entry"/utf8>>}],
                                Instrs
                            ),
                            With_exit = lists:append(
                                With_entry,
                                [{label, <<"exit"/utf8>>}]
                            ),
                            {program, With_exit}
                    end
            end
    end.

-file("src/tacky.gleam", 175).
-spec to_assembly(program(), binary()) -> assembly:assembly().
to_assembly(P, Name) ->
    case P of
        {program, Instrs} ->
            Maybe = begin
                _pipe = Instrs,
                gleam@list:filter(_pipe, fun(I) -> case I of
                            {move, {imm, _}, {reg, <<"ret"/utf8>>}} ->
                                true;

                            _ ->
                                false
                        end end)
            end,
            case Maybe of
                [{move, {imm, V}, {reg, _}} | _] ->
                    {program,
                        {function, Name, [{mov, {imm, V}, register}, ret]}};

                _ ->
                    {program, {function, Name, [ret]}}
            end
    end.
