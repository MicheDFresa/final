-module(assembly).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src\\assembly.gleam").
-export_type([operand/0, instruction/0, function_definition/0, assembly/0]).

-type operand() :: {imm, integer()} | register.

-type instruction() :: {mov, operand(), operand()} | ret.

-type function_definition() :: {function, binary(), list(instruction())}.

-type assembly() :: {program, function_definition()}.


