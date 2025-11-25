-module(ast_printer).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/ast_printer.gleam").
-export([write_program_to_file/2]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-file("src/ast_printer.gleam", 83).
?DOC(
    " Converts an Expression AST node into a string representation with indentation\n"
    "\n"
    " Expression serialization strategy:\n"
    " - Uses indentation to maintain nested structure\n"
    " - Supports constant integer expressions\n"
    "\n"
    " Parameters:\n"
    " - expr: the AST expression node to serialize\n"
    " - indent: current indentation level for formatting\n"
).
-spec expression_to_string(ast:expression(), integer()) -> binary().
expression_to_string(Expr, Indent) ->
    Pad = gleam@string:repeat(<<" "/utf8>>, Indent),
    case Expr of
        {constant, I} ->
            <<<<<<Pad/binary, "Constant: "/utf8>>/binary,
                    (erlang:integer_to_binary(I))/binary>>/binary,
                "\n"/utf8>>;

        {unary, Op, E} ->
            Opname = case Op of
                negate ->
                    <<"-"/utf8>>;

                complement ->
                    <<"~"/utf8>>
            end,
            <<<<<<<<Pad/binary, "Unary: "/utf8>>/binary, Opname/binary>>/binary,
                    "\n"/utf8>>/binary,
                (expression_to_string(E, Indent + 2))/binary>>;

        {binary, Op@1, L, R} ->
            Opname@1 = case Op@1 of
                add ->
                    <<"+"/utf8>>;

                subtract ->
                    <<"-"/utf8>>;

                multiply ->
                    <<"*"/utf8>>;

                divide ->
                    <<"/"/utf8>>;

                remainder ->
                    <<"%"/utf8>>
            end,
            <<<<<<<<<<Pad/binary, "Binary: "/utf8>>/binary, Opname@1/binary>>/binary,
                        "\n"/utf8>>/binary,
                    (expression_to_string(L, Indent + 2))/binary>>/binary,
                (expression_to_string(R, Indent + 2))/binary>>
    end.

-file("src/ast_printer.gleam", 65).
?DOC(
    " Converts a Statement AST node into a string representation with indentation\n"
    "\n"
    " Statement serialization strategy:\n"
    " - Uses indentation for readability\n"
    " - Supports Return statements by converting contained expressions\n"
    "\n"
    " Parameters:\n"
    " - statement: the AST statement node to serialize\n"
    " - indent: current indentation level for nested formatting\n"
).
-spec statement_to_string(ast:statement(), integer()) -> binary().
statement_to_string(Statement, Indent) ->
    Pad = gleam@string:repeat(<<" "/utf8>>, Indent),
    case Statement of
        {return, Expr} ->
            <<<<Pad/binary, "Return:\n"/utf8>>/binary,
                (expression_to_string(Expr, Indent + 2))/binary>>
    end.

-file("src/ast_printer.gleam", 49).
?DOC(
    " Converts a FunctionDefinition AST node into a string representation\n"
    "\n"
    " Function serialization strategy:\n"
    " - Includes function name\n"
    " - Converts the function body statement to string with indentation\n"
    "\n"
    " Parameters:\n"
    " - func: the function AST node to serialize\n"
).
-spec function_to_string(ast:function_definition()) -> binary().
function_to_string(Func) ->
    case Func of
        {function, Name, Body} ->
            <<<<<<"Function: "/utf8, Name/binary>>/binary, "\n"/utf8>>/binary,
                (statement_to_string(Body, 2))/binary>>
    end.

-file("src/ast_printer.gleam", 35).
?DOC(
    " Attempt to write the serialized AST to file\n"
    " Converts a Program AST node into a string representation\n"
    "\n"
    " Serialization strategy:\n"
    " - Converts the top-level Program node into its contained function string\n"
    " - Ensures consistent formatting for function representation\n"
).
-spec program_to_string(ast:program()) -> binary().
program_to_string(Program) ->
    case Program of
        {program, Func} ->
            function_to_string(Func)
    end.

-file("src/ast_printer.gleam", 20).
?DOC(
    " Writes the entire AST of a program to a file\n"
    "\n"
    " File output strategy:\n"
    " - Converts the Program data structure into a string representation\n"
    " - Writes the resulting string to the specified file\n"
    " - Handles possible file writing errors and reports them to the console\n"
    "\n"
    " Parameters:\n"
    " - program: the AST to serialize\n"
    " - filename: target file path where AST will be written\n"
).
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
