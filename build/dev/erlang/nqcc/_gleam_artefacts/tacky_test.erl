-module(tacky_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test/tacky_test.gleam").
-export([tacky_program_to_string_test/0, lower_return_constant_test/0, lower_return_unary_neg_test/0, parse_binary_precedence_test/0, tacky_lower_binary_constant_test/0]).

-file("test/tacky_test.gleam", 8).
-spec tacky_program_to_string_test() -> nil.
tacky_program_to_string_test() ->
    P = {program,
        [{label, <<"entry"/utf8>>},
            {move, {imm, 1}, {reg, <<"r0"/utf8>>}},
            {label, <<"exit"/utf8>>}]},
    S = tacky:program_to_string(P),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"label entry"/utf8>>)
    ),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"mov 1, r0"/utf8>>)
    ),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"label exit"/utf8>>)
    ).

-file("test/tacky_test.gleam", 22).
-spec lower_return_constant_test() -> nil.
lower_return_constant_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 7}}}},
    Lowered = tacky:lower_program(Program),
    S = tacky:program_to_string(Lowered),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"mov 7, ret"/utf8>>)
    ),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"label exit"/utf8>>)
    ).

-file("test/tacky_test.gleam", 31).
-spec lower_return_unary_neg_test() -> nil.
lower_return_unary_neg_test() ->
    Program = {program,
        {function, <<"main"/utf8>>, {return, {unary, negate, {constant, 5}}}}},
    Lowered = tacky:lower_program(Program),
    S = tacky:program_to_string(Lowered),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"mov -5, ret"/utf8>>)
    ).

-file("test/tacky_test.gleam", 44).
-spec parse_binary_precedence_test() -> nil.
parse_binary_precedence_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        {constant, 1},
        plus,
        {constant, 2},
        star,
        {constant, 3},
        semicolon,
        close_brace],
    case parser:parse(Tokens) of
        {ok, {program, {function, _, {return, {binary, Op, _, R}}}}} ->
            case Op of
                add ->
                    gleeunit@should:be_true(true);

                _ ->
                    gleeunit@should:be_true(false)
            end,
            case R of
                {binary, Op2, _, _} ->
                    case Op2 of
                        multiply ->
                            gleeunit@should:be_true(true);

                        _ ->
                            gleeunit@should:be_true(false)
                    end;

                _ ->
                    gleeunit@should:be_true(false)
            end;

        _ ->
            gleeunit@should:be_true(false)
    end.

-file("test/tacky_test.gleam", 82).
-spec tacky_lower_binary_constant_test() -> nil.
tacky_lower_binary_constant_test() ->
    Program = {program,
        {function,
            <<"main"/utf8>>,
            {return, {binary, add, {constant, 2}, {constant, 3}}}}},
    Lowered = tacky:lower_program(Program),
    S = tacky:program_to_string(Lowered),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"mov 5, ret"/utf8>>)
    ).
