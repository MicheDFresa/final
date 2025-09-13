-module(ast_printer_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test\\ast_printer_test.gleam").
-export([print_program_output_test/0]).

-file("test\\ast_printer_test.gleam", 6).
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
