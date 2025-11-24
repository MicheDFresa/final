-module(tacky_lower_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test/tacky_lower_test.gleam").
-export([lower_return_constant_test/0, lower_return_unary_neg_test/0]).

-file("test/tacky_lower_test.gleam", 7).
-spec lower_return_constant_test() -> nil.
lower_return_constant_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 42}}}},
    T = tacky_lower:lower_program(Program),
    S = tacky:program_to_string(T),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"mov 42, ret"/utf8>>)
    ).

-file("test/tacky_lower_test.gleam", 14).
-spec lower_return_unary_neg_test() -> nil.
lower_return_unary_neg_test() ->
    Program = {program,
        {function, <<"main"/utf8>>, {return, {unary, negate, {constant, 5}}}}},
    T = tacky_lower:lower_program(Program),
    S = tacky:program_to_string(T),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"mov -5, ret"/utf8>>)
    ).
