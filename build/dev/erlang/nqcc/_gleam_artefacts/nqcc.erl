-module(nqcc).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src\\nqcc.gleam").
-export([main/0]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-file("src\\nqcc.gleam", 126).
?DOC(
    " Convert assembly code to object file (.o) without linking\n"
    "\n"
    " Object file generation strategy:\n"
    " - Use GCC to assemble .s file into .o object file\n"
    " - Stop before linking step to produce relocatable object file\n"
    " - Preserve assembly file after object generation\n"
    " - Generate .o file with same base name as assembly file\n"
    "\n"
    " Why generate object files:\n"
    " - Enables separate compilation and later linking\n"
    " - Standard practice in multi-file C projects\n"
    " - Allows inspection of object code and symbols\n"
    " - Matches gcc -c flag behavior\n"
).
-spec assemble_to_object(binary()) -> {ok, nil} | {error, binary()}.
assemble_to_object(Assembly_file) ->
    Object_file = utils:replace_extension(Assembly_file, <<".o"/utf8>>),
    case utils:run_command(
        <<"gcc"/utf8>>,
        [<<"-c"/utf8>>, Assembly_file, <<"-o"/utf8>>, Object_file]
    ) of
        {ok, _} ->
            {ok, nil};

        {error, _} ->
            {error, <<"Object file generation failed"/utf8>>}
    end.

-file("src\\nqcc.gleam", 154).
?DOC(
    " Convert assembly code to executable binary through assembling and linking\n"
    "\n"
    " Assembly and linking strategy:\n"
    " - Use GCC as assembler and linker for platform compatibility\n"
    " - Generate executable with same base name as assembly file\n"
    " - Handle platform-specific object file formats and linking\n"
    " - Clean up intermediate assembly files after linking\n"
    "\n"
    " Why use GCC for assembly/linking:\n"
    " - Handles platform-specific assembler syntax and object formats\n"
    " - Manages system libraries and runtime linkage automatically\n"
    " - Provides consistent behavior across different operating systems\n"
    " - Eliminates need to implement assembler and linker ourselves\n"
    " - Matches standard compilation toolchain behavior\n"
    "\n"
    " Executable naming logic:\n"
    " - Remove .s extension to create executable name\n"
    " - Follows Unix convention (source.c -> source executable)\n"
    " - Enables easy execution of compiled programs\n"
    " - Consistent with other compilers (gcc, clang)\n"
).
-spec assemble_and_link(binary()) -> {ok, nil} | {error, binary()}.
assemble_and_link(Assembly_file) ->
    utils:with_cleanup(
        Assembly_file,
        false,
        fun(Assembly_file@1) ->
            Output_file = utils:chop_extension(Assembly_file@1),
            case utils:run_command(
                <<"gcc"/utf8>>,
                [Assembly_file@1, <<"-o"/utf8>>, Output_file]
            ) of
                {ok, _} ->
                    {ok, nil};

                {error, _} ->
                    {error, <<"Assembly and linking failed"/utf8>>}
            end
        end
    ).

-file("src\\nqcc.gleam", 79).
?DOC(
    " Main compilation driver that orchestrates the entire compilation pipeline\n"
    "\n"
    " Compilation pipeline architecture:\n"
    " - Validate input file extension for early error detection\n"
    " - Execute core compilation stages directly on source (lex/parse/codegen/emit)\n"
    " - Handle assembly and linking for executable generation\n"
    " - Automatic cleanup of intermediate files after compilation\n"
    "\n"
    " Resource management strategy:\n"
    " - Use with_cleanup for automatic file cleanup (RAII pattern)\n"
    " - Assembly files are cleaned up after linking for executable stage\n"
    " - Object files are preserved for separate compilation workflow\n"
    "\n"
    " Error handling approach:\n"
    " - Fail fast on invalid file extensions\n"
    " - Propagate detailed errors from each compilation stage\n"
    " - Clean up resources even when errors occur\n"
    " - Provide context-specific error messages for debugging\n"
    "\n"
    " Why this pipeline design:\n"
    " - Works directly with C source code without external preprocessing\n"
    " - Separates concerns: compilation vs linking\n"
    " - Enables partial compilation for debugging and development\n"
    " - Automatic resource management prevents file system pollution\n"
    " - Clear error propagation makes debugging compilation issues easier\n"
).
-spec run_driver(cli:config()) -> {ok, nil} | {error, binary()}.
run_driver(Config) ->
    gleam@result:'try'(
        utils:validate_extension(erlang:element(6, Config)),
        fun(_) -> case erlang:element(5, Config) of
                true ->
                    utils:clean_project_files(erlang:element(6, Config)),
                    {ok, nil};

                false ->
                    case compiler:compile(
                        erlang:element(2, Config),
                        erlang:element(6, Config),
                        erlang:element(3, Config)
                    ) of
                        {ok, _} ->
                            case erlang:element(2, Config) of
                                object ->
                                    Assembly_file = utils:replace_extension(
                                        erlang:element(6, Config),
                                        <<".s"/utf8>>
                                    ),
                                    assemble_to_object(Assembly_file);

                                executable ->
                                    Assembly_file@1 = utils:replace_extension(
                                        erlang:element(6, Config),
                                        <<".s"/utf8>>
                                    ),
                                    assemble_and_link(Assembly_file@1);

                                _ ->
                                    {ok, nil}
                            end;

                        {error, E} ->
                            {error,
                                <<"Compilation failed: "/utf8,
                                    (gleam@string:inspect(E))/binary>>}
                    end
            end end
    ).

-file("src\\nqcc.gleam", 47).
?DOC(
    " Handle parsed command configuration and execute compilation\n"
    "\n"
    " Command handling strategy:\n"
    " - Receive validated configuration from CLI parsing\n"
    " - Execute compilation pipeline with error handling\n"
    " - Provide user-friendly success/error messages\n"
    " - Convert Result types to appropriate exit behavior\n"
    "\n"
    " Why separate from main:\n"
    " - Enables testing with different configurations\n"
    " - Isolates CLI parsing from compilation logic\n"
    " - Makes error handling explicit and consistent\n"
    " - Follows command pattern for user actions\n"
    " - Simplifies main function to pure application setup\n"
).
-spec handle_command(cli:config()) -> nil.
handle_command(Config) ->
    case run_driver(Config) of
        {ok, _} ->
            gleam_stdlib:println(<<"Compilation successful"/utf8>>);

        {error, E} ->
            gleam_stdlib:println(<<"Error: "/utf8, E/binary>>)
    end.

-file("src\\nqcc.gleam", 28).
?DOC(
    " Main entry point for the nqcc C compiler\n"
    "\n"
    " Application bootstrap strategy:\n"
    " - Create CLI application with command configuration\n"
    " - Delegate command handling to separate function for testability\n"
    " - Use dependency injection pattern for clean separation of concerns\n"
    " - Keep main function minimal and focused on application setup\n"
    "\n"
    " Why this design:\n"
    " - Separates CLI setup from business logic (single responsibility)\n"
    " - Makes the application testable by injecting different handlers\n"
    " - Follows standard pattern for CLI applications in functional languages\n"
    " - Enables different execution contexts (testing, production, etc.)\n"
    " - Clean separation allows easy modification of CLI behavior\n"
).
-spec main() -> nil.
main() ->
    App = cli:create_app(fun handle_command/1),
    cli:run_app(App).
