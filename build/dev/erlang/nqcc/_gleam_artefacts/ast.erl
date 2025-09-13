-module(ast).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src\\ast.gleam").
-export_type([expression/0, statement/0, function_definition/0, program/0]).

-type expression() :: {constant, integer()}.

-type statement() :: {return, expression()}.

-type function_definition() :: {function, binary(), statement()}.

-type program() :: {program, function_definition()}.


