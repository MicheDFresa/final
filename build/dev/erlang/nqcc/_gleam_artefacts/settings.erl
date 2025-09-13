-module(settings).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src\\settings.gleam").
-export_type([stage/0, platform/0]).

-type stage() :: lex | parse | codegen | assembly | object | executable.

-type platform() :: o_s_x | linux.


