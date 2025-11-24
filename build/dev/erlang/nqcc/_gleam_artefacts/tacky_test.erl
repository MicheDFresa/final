-module(tacky_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test/tacky_test.gleam").
-export([tacky_program_to_string_test/0, lower_return_constant_test/0, lower_return_unary_neg_test/0]).

-file("test/tacky_test.gleam", 6).
-spec tacky_program_to_string_test() -> nil.
tacky_program_to_string_test() ->
    P = {program,
        [{label, <<"start"/utf8>>},
            {move, {imm, 1}, {reg, <<"r1"/utf8>>}},
            {neg, {reg, <<"r1"/utf8>>}, {reg, <<"r2"/utf8>>}},
            {jump, <<"end"/utf8>>},
            {label, <<"end"/utf8>>}]},
    S = tacky:program_to_string(P),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"label start"/utf8>>)
    ),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"mov 1, r1"/utf8>>)
    ),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"neg r1 -> r2"/utf8>>)
    ).

-file("test/tacky_test.gleam", 23).
-spec lower_return_constant_test() -> nil.
lower_return_constant_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 42}}}},
    T = tacky:lower_program(Program),
    S = tacky:program_to_string(T),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"mov 42, ret"/utf8>>)
    ).

-file("test/tacky_test.gleam", 30).
-spec lower_return_unary_neg_test() -> nil.
lower_return_unary_neg_test() ->
    Program = {program,
        {function, <<"main"/utf8>>, {return, {unary, negate, {constant, 5}}}}},
    T = tacky:lower_program(Program),
    S = tacky:program_to_string(T),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"mov -5, ret"/utf8>>)
    ).
