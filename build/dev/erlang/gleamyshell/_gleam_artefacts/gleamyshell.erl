-module(gleamyshell).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src\\gleamyshell.gleam").
-export([execute/3, cwd/0, os/0, home_directory/0, env/1, which/1]).
-export_type([command_output/0, os_family/0, os/0]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-type command_output() :: {command_output, integer(), binary()}.

-type os_family() :: {unix, os()} | windows.

-type os() :: darwin |
    free_bsd |
    open_bsd |
    linux |
    sun_os |
    {other_os, binary()}.

-file("src\\gleamyshell.gleam", 58).
?DOC(
    " Executes the given command with arguments.\n"
    "\n"
    " ## Example\n"
    " \n"
    " ```gleam\n"
    " case gleamyshell.execute(\"whoami\", in: \".\", args: []) {\n"
    "   Ok(CommandOutput(0, username)) ->\n"
    "     io.println(\"Hello there, \" <> string.trim(username) <> \"!\")\n"
    "   Ok(CommandOutput(exit_code, output)) ->\n"
    "     io.println(\n"
    "       \"Whoops!\\nError (\"\n"
    "       <> int.to_string(exit_code)\n"
    "       <> \"): \"\n"
    "       <> string.trim(output),\n"
    "     )\n"
    "   Error(reason) -> io.println(\"Fatal: \" <> reason)\n"
    " }\n"
    " ```\n"
).
-spec execute(binary(), binary(), list(binary())) -> {ok, command_output()} |
    {error, binary()}.
execute(Executable, Working_directory, Args) ->
    gleamyshell_ffi:execute(Executable, Working_directory, Args).

-file("src\\gleamyshell.gleam", 77).
?DOC(
    " Returns the current working directory.\n"
    " \n"
    " ## Example\n"
    " \n"
    " ```gleam\n"
    " case gleamyshell.cwd() {\n"
    "   Ok(working_directory) ->\n"
    "     io.println(\"Current working directory: \" <> working_directory)\n"
    "   Error(_) -> io.println(\"Couldn't detect the current working directory.\")\n"
    " }\n"
    " ```\n"
).
-spec cwd() -> {ok, binary()} | {error, nil}.
cwd() ->
    gleamyshell_ffi:cwd().

-file("src\\gleamyshell.gleam", 91).
?DOC(
    " Returns information about the host's operating system.\n"
    " \n"
    " ## Example\n"
    " \n"
    " ```gleam\n"
    " case gleamyshell.os() {\n"
    "   Windows -> io.println(\"Doing stuff on Windows.\")\n"
    "   Unix(_) -> io.println(\"Doing stuff on a Unix(-like) system.\")\n"
    " }\n"
    " ```\n"
).
-spec os() -> os_family().
os() ->
    gleamyshell_ffi:os().

-file("src\\gleamyshell.gleam", 106).
?DOC(
    " Returns the home directory of the current user.\n"
    " \n"
    " ## Example\n"
    " \n"
    " ```gleam\n"
    " case gleamyshell.home_directory() {\n"
    "   Ok(home_directory) -> io.println(\"Home directory: \" <> home_directory)\n"
    "   Error(_) ->\n"
    "     io.println(\"Couldn't detect the home directory of the current user.\")\n"
    " }\n"
    " ```\n"
).
-spec home_directory() -> {ok, binary()} | {error, nil}.
home_directory() ->
    gleamyshell_ffi:home_directory().

-file("src\\gleamyshell.gleam", 121).
?DOC(
    " Returns the value of the given environment variable if it is set.\n"
    " \n"
    " ## Example\n"
    " \n"
    " ```gleam\n"
    " case gleamyshell.env(\"JAVA_HOME\") {\n"
    "   Ok(dir) -> io.println(\"Java runtime location: \" <> dir)\n"
    "   Error(_) -> \n"
    "     io.println(\"The location of the Java runtime could not be found.\")\n"
    " }\n"
    " ```\n"
).
-spec env(binary()) -> {ok, binary()} | {error, nil}.
env(Identifier) ->
    gleamyshell_ffi:env(Identifier).

-file("src\\gleamyshell.gleam", 135).
?DOC(
    " Returns the location of the given executable if it could be found.\n"
    " \n"
    " ## Example\n"
    " \n"
    " ```gleam\n"
    " case gleamyshell.which(\"git\") {\n"
    "   Ok(_) -> io.println(\"Doing something with Git.\")\n"
    "   Error(_) -> io.println(\"Git could not be found.\")\n"
    " }\n"
    " ```\n"
).
-spec which(binary()) -> {ok, binary()} | {error, nil}.
which(Executable) ->
    gleamyshell_ffi:which(Executable).
