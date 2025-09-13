-module(ast_printer).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src\\ast_printer.gleam").
-export([write_program_to_file/2]).

-file("src\\ast_printer.gleam", 39).
-spec expression_to_string(ast:expression(), integer()) -> binary().
expression_to_string(Expr, Indent) ->
    Pad = gleam@string:repeat(<<" "/utf8>>, Indent),
    case Expr of
        {constant, I} ->
            <<<<<<Pad/binary, "Constant: "/utf8>>/binary,
                    (erlang:integer_to_binary(I))/binary>>/binary,
                "\n"/utf8>>
    end.

-file("src\\ast_printer.gleam", 31).
-spec statement_to_string(ast:statement(), integer()) -> binary().
statement_to_string(Statement, Indent) ->
    Pad = gleam@string:repeat(<<" "/utf8>>, Indent),
    case Statement of
        {return, Expr} ->
            <<<<Pad/binary, "Return:\n"/utf8>>/binary,
                (expression_to_string(Expr, Indent + 2))/binary>>
    end.

-file("src\\ast_printer.gleam", 24).
-spec function_to_string(ast:function_definition()) -> binary().
function_to_string(Func) ->
    case Func of
        {function, Name, Body} ->
            <<<<<<"Function: "/utf8, Name/binary>>/binary, "\n"/utf8>>/binary,
                (statement_to_string(Body, 2))/binary>>
    end.

-file("src\\ast_printer.gleam", 18).
-spec program_to_string(ast:program()) -> binary().
program_to_string(Program) ->
    case Program of
        {program, Func} ->
            function_to_string(Func)
    end.

-file("src\\ast_printer.gleam", 10).
-spec write_program_to_file(ast:program(), binary()) -> nil.
write_program_to_file(Program, Filename) ->
    Output = program_to_string(Program),
    case simplifile:write(Filename, Output) of
        {ok, _} ->
            nil;

        {error, E} ->
            gleam_stdlib:println(
                <<"Error writing AST to file: "/utf8,
                    (gleam@string:inspect(E))/binary>>
            )
    end.
