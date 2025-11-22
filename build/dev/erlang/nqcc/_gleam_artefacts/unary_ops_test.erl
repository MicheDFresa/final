-module(unary_ops_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test/unary_ops_test.gleam").
-export([unary_ops_print_test/0]).

-file("test/unary_ops_test.gleam", 7).
-spec unary_ops_print_test() -> nil.
unary_ops_print_test() ->
    Neg_expr = {unary, negate, {constant, 42}},
    Neg_prog = {program, {function, <<"main"/utf8>>, {return, Neg_expr}}},
    Neg_file = <<"ast_unary_neg.txt"/utf8>>,
    ast_printer:write_program_to_file(Neg_prog, Neg_file),
    case simplifile:read(Neg_file) of
        {ok, Actual} ->
            gleeunit@should:be_true(
                gleam_stdlib:contains_string(Actual, <<"Unary: -"/utf8>>)
            ),
            gleeunit@should:be_true(
                gleam_stdlib:contains_string(Actual, <<"Constant: 42"/utf8>>)
            );

        {error, _} ->
            gleeunit@should:be_true(false)
    end,
    C_expr = {unary, complement, {constant, 5}},
    C_prog = {program, {function, <<"main"/utf8>>, {return, C_expr}}},
    C_file = <<"ast_unary_comp.txt"/utf8>>,
    ast_printer:write_program_to_file(C_prog, C_file),
    case simplifile:read(C_file) of
        {ok, Actual@1} ->
            gleeunit@should:be_true(
                gleam_stdlib:contains_string(Actual@1, <<"Unary: ~"/utf8>>)
            ),
            gleeunit@should:be_true(
                gleam_stdlib:contains_string(Actual@1, <<"Constant: 5"/utf8>>)
            );

        {error, _} ->
            gleeunit@should:be_true(false)
    end.
