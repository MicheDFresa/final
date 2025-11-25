-module(tacky).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/tacky.gleam").
-export([operand_to_string/1, instr_to_string/1, program_to_string/1, lower_program/1, to_assembly/2]).
-export_type([instr/0, operand/0, program/0, lower_result/0]).

-type instr() :: {move, operand(), operand()} |
    {add, operand(), operand(), operand()} |
    {sub, operand(), operand(), operand()} |
    {mul, operand(), operand(), operand()} |
    {'div', operand(), operand(), operand()} |
    {'rem', operand(), operand(), operand()} |
    {neg, operand(), operand()} |
    {label, binary()} |
    {jump, binary()}.

-type operand() :: {reg, binary()} | {imm, integer()}.

-type program() :: {program, list(instr())}.

-type lower_result() :: {result, list(instr()), integer()}.

-file("src/tacky.gleam", 28).
-spec operand_to_string(operand()) -> binary().
operand_to_string(Op) ->
    case Op of
        {reg, R} ->
            R;

        {imm, I} ->
            erlang:integer_to_binary(I)
    end.

-file("src/tacky.gleam", 35).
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

        {mul, A@2, B@2, Dst@3} ->
            <<<<<<<<<<"mul "/utf8, (operand_to_string(A@2))/binary>>/binary,
                            ", "/utf8>>/binary,
                        (operand_to_string(B@2))/binary>>/binary,
                    " -> "/utf8>>/binary,
                (operand_to_string(Dst@3))/binary>>;

        {'div', A@3, B@3, Dst@4} ->
            <<<<<<<<<<"div "/utf8, (operand_to_string(A@3))/binary>>/binary,
                            ", "/utf8>>/binary,
                        (operand_to_string(B@3))/binary>>/binary,
                    " -> "/utf8>>/binary,
                (operand_to_string(Dst@4))/binary>>;

        {'rem', A@4, B@4, Dst@5} ->
            <<<<<<<<<<"rem "/utf8, (operand_to_string(A@4))/binary>>/binary,
                            ", "/utf8>>/binary,
                        (operand_to_string(B@4))/binary>>/binary,
                    " -> "/utf8>>/binary,
                (operand_to_string(Dst@5))/binary>>;

        {neg, Src@1, Dst@6} ->
            <<<<<<"neg "/utf8, (operand_to_string(Src@1))/binary>>/binary,
                    " -> "/utf8>>/binary,
                (operand_to_string(Dst@6))/binary>>;

        {label, Name} ->
            <<"label "/utf8, Name/binary>>;

        {jump, Name@1} ->
            <<"jump "/utf8, Name@1/binary>>
    end.

-file("src/tacky.gleam", 81).
-spec program_to_string(program()) -> binary().
program_to_string(P) ->
    case P of
        {program, Instrs} ->
            _pipe = Instrs,
            _pipe@1 = gleam@list:map(_pipe, fun instr_to_string/1),
            gleam@string:join(_pipe@1, <<"\n"/utf8>>)
    end.

-file("src/tacky.gleam", 95).
-spec fresh_tmp(integer()) -> binary().
fresh_tmp(N) ->
    <<"t"/utf8, (erlang:integer_to_binary(N))/binary>>.

-file("src/tacky.gleam", 184).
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

        {binary, Op, Left, Right} ->
            case {Left, Right} of
                {{constant, A}, {constant, B}} ->
                    V = case Op of
                        add ->
                            A + B;

                        subtract ->
                            A - B;

                        multiply ->
                            A * B;

                        divide ->
                            case B of
                                0 -> 0;
                                Gleam@denominator -> A div Gleam@denominator
                            end;

                        remainder ->
                            case B of
                                0 -> 0;
                                Gleam@denominator@1 -> A rem Gleam@denominator@1
                            end
                    end,
                    {result,
                        [{move,
                                {imm, V},
                                {reg,
                                    <<"r"/utf8,
                                        (erlang:integer_to_binary(Next_tmp))/binary>>}}],
                        Next_tmp + 1};

                {_, _} ->
                    case lower_expression(Left, Next_tmp) of
                        {result, Lhs_instrs, Next1} ->
                            case lower_expression(Right, Next1) of
                                {result, Rhs_instrs, Next2} ->
                                    A_reg = {reg,
                                        <<"r"/utf8,
                                            (erlang:integer_to_binary(Next1 - 1))/binary>>},
                                    B_reg = {reg,
                                        <<"r"/utf8,
                                            (erlang:integer_to_binary(Next2 - 1))/binary>>},
                                    Dst = {reg,
                                        <<"r"/utf8,
                                            (erlang:integer_to_binary(Next2))/binary>>},
                                    Instr = case Op of
                                        add ->
                                            {add, A_reg, B_reg, Dst};

                                        subtract ->
                                            {sub, A_reg, B_reg, Dst};

                                        multiply ->
                                            {mul, A_reg, B_reg, Dst};

                                        divide ->
                                            {'div', A_reg, B_reg, Dst};

                                        remainder ->
                                            {'rem', A_reg, B_reg, Dst}
                                    end,
                                    {result,
                                        lists:append(
                                            lists:append(Lhs_instrs, Rhs_instrs),
                                            [Instr]
                                        ),
                                        Next2 + 1}
                            end
                    end
            end;

        {unary, Op@1, Inner} ->
            case Inner of
                {constant, I@1} ->
                    V@1 = case Op@1 of
                        negate ->
                            - I@1;

                        complement ->
                            - I@1 - 1
                    end,
                    {result,
                        [{move,
                                {imm, V@1},
                                {reg,
                                    <<"r"/utf8,
                                        (erlang:integer_to_binary(Next_tmp))/binary>>}}],
                        Next_tmp + 1};

                _ ->
                    case lower_expression(Inner, Next_tmp) of
                        {result, Inner_instrs, Next1@1} ->
                            Dst@1 = {reg,
                                <<"r"/utf8,
                                    (erlang:integer_to_binary(Next1@1))/binary>>},
                            Op_instr = case Op@1 of
                                negate ->
                                    {neg,
                                        {reg,
                                            <<"r"/utf8,
                                                (erlang:integer_to_binary(
                                                    Next1@1 - 1
                                                ))/binary>>},
                                        Dst@1};

                                complement ->
                                    {neg,
                                        {reg,
                                            <<"r"/utf8,
                                                (erlang:integer_to_binary(
                                                    Next1@1 - 1
                                                ))/binary>>},
                                        Dst@1}
                            end,
                            {result,
                                lists:append(Inner_instrs, [Op_instr]),
                                Next1@1 + 1}
                    end
            end
    end.

-file("src/tacky.gleam", 124).
-spec lower_return(ast:expression(), integer()) -> lower_result().
lower_return(Expr, Next_tmp) ->
    case Expr of
        {constant, I} ->
            {result,
                [{move, {imm, I}, {reg, <<"ret"/utf8>>}},
                    {jump, <<"exit"/utf8>>}],
                Next_tmp};

        {binary, Op, Left, Right} ->
            case lower_expression({binary, Op, Left, Right}, Next_tmp) of
                {result, Instrs, Next1} ->
                    case Instrs of
                        [{move, {imm, V}, {reg, _}} | _] ->
                            {result,
                                [{move, {imm, V}, {reg, <<"ret"/utf8>>}},
                                    {jump, <<"exit"/utf8>>}],
                                Next1};

                        _ ->
                            Src = {reg,
                                <<"r"/utf8,
                                    (erlang:integer_to_binary(Next1 - 1))/binary>>},
                            Full = lists:append(
                                Instrs,
                                [{move, Src, {reg, <<"ret"/utf8>>}},
                                    {jump, <<"exit"/utf8>>}]
                            ),
                            {result, Full, Next1}
                    end
            end;

        {unary, Op@1, Inner} ->
            case Inner of
                {constant, I@1} ->
                    V@1 = case Op@1 of
                        negate ->
                            - I@1;

                        complement ->
                            - I@1 - 1
                    end,
                    {result,
                        [{move, {imm, V@1}, {reg, <<"ret"/utf8>>}},
                            {jump, <<"exit"/utf8>>}],
                        Next_tmp};

                _ ->
                    Tmp_name = fresh_tmp(Next_tmp),
                    case lower_expression(Inner, Next_tmp + 1) of
                        {result, Inner_instrs, Next1@1} ->
                            Op_instr = case Op@1 of
                                negate ->
                                    {neg,
                                        {reg, Tmp_name},
                                        {reg, <<"ret"/utf8>>}};

                                complement ->
                                    {neg,
                                        {reg, Tmp_name},
                                        {reg, <<"ret"/utf8>>}}
                            end,
                            Extra = case Op@1 of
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
                            Full@1 = lists:append(Inner_instrs, Rest2),
                            {result, Full@1, Next1@1}
                    end
            end
    end.

-file("src/tacky.gleam", 118).
-spec lower_statement(ast:statement(), integer()) -> lower_result().
lower_statement(S, Next_tmp) ->
    case S of
        {return, Expr} ->
            lower_return(Expr, Next_tmp)
    end.

-file("src/tacky.gleam", 99).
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

-file("src/tacky.gleam", 262).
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
