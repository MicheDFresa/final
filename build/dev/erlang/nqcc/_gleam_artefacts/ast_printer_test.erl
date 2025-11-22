-module(ast_printer_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test/ast_printer_test.gleam").
-export([print_program_output_test/0, print_program_unary_negate_test/0, print_program_unary_complement_test/0]).

-file("test/ast_printer_test.gleam", 7).
-spec print_program_output_test() -> nil.
print_program_output_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 42}}}},
    Filename = <<"ast_output_test.txt"/utf8>>,
    ast_printer:write_program_to_file(Program, Filename),
    Expected = <<"Function: main\n  Return:\n    Constant: 42\n"/utf8>>,
    case simplifile:read(Filename) of
        {ok, Actual} ->
            gleeunit@should:equal(Actual, Expected);

        {error, _} ->
            gleeunit@should:be_true(false)
    end.

-file("test/ast_printer_test.gleam", 18).
-spec print_program_unary_negate_test() -> nil.
print_program_unary_negate_test() ->
    Program = {program,
        {function, <<"main"/utf8>>, {return, {unary, negate, {constant, 42}}}}},
    Filename = <<"ast_unary_neg.txt"/utf8>>,
    ast_printer:write_program_to_file(Program, Filename),
    case simplifile:read(Filename) of
        {ok, Actual} ->
            gleeunit@should:be_true(
                gleam_stdlib:contains_string(Actual, <<"Unary: -"/utf8>>)
            ),
            gleeunit@should:be_true(
                gleam_stdlib:contains_string(Actual, <<"Constant: 42"/utf8>>)
            );

        {error, _} ->
            gleeunit@should:be_true(false)
    end.

-file("test/ast_printer_test.gleam", 35).
-spec print_program_unary_complement_test() -> nil.
print_program_unary_complement_test() ->
    Program = {program,
        {function,
            <<"main"/utf8>>,
            {return, {unary, complement, {constant, 5}}}}},
    Filename = <<"ast_unary_comp.txt"/utf8>>,
    ast_printer:write_program_to_file(Program, Filename),
    case simplifile:read(Filename) of
        {ok, Actual} ->
            gleeunit@should:be_true(
                gleam_stdlib:contains_string(Actual, <<"Unary: ~"/utf8>>)
            ),
            gleeunit@should:be_true(
                gleam_stdlib:contains_string(Actual, <<"Constant: 5"/utf8>>)
            );

        {error, _} ->
            gleeunit@should:be_true(false)
    end.
