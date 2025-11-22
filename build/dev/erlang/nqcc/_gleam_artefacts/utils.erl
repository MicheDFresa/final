-module(utils).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/utils.gleam").
-export([get_extension/1, validate_extension/1, replace_extension/2, chop_extension/1, run_command/2, cleanup_file/2, with_cleanup/3, clean_project_files/1, clean_ast_output/0, clean_test_ast_output/0]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-file("src/utils.gleam", 43).
?DOC(
    " Extract the file extension from a filename including the dot\n"
    "\n"
    " Extension parsing logic:\n"
    " - Split filename on dots to handle cases like \"file.tar.gz\"\n"
    " - Take the last part after the final dot as the extension\n"
    " - Include the dot in the result (\".c\" not \"c\") for consistency\n"
    " - Return empty string for files without extensions\n"
    "\n"
    " Why this approach:\n"
    " - Handles complex filenames with multiple dots correctly\n"
    " - Empty string return is safe and testable (no null/undefined)\n"
    " - Including the dot makes pattern matching easier (.c | .h)\n"
    " - Uses Gleam's safe list operations (no index out of bounds)\n"
    " - Consistent with common file system utilities behavior\n"
).
-spec get_extension(binary()) -> binary().
get_extension(Filename) ->
    case gleam@string:split(Filename, <<"."/utf8>>) of
        [_] ->
            <<""/utf8>>;

        Parts ->
            <<"."/utf8, (case gleam@list:last(Parts) of
                    {ok, Ext} ->
                        Ext;

                    {error, _} ->
                        <<""/utf8>>
                end)/binary>>
    end.

-file("src/utils.gleam", 22).
?DOC(
    " Validate that a filename has an acceptable C source file extension\n"
    "\n"
    " C compiler input validation strategy:\n"
    " - Only accept .c (source) and .h (header) files for compilation\n"
    " - Reject other extensions early to provide clear error messages\n"
    " - Uses get_extension for consistent extension parsing logic\n"
    "\n"
    " Why this design:\n"
    " - Fail-fast principle: catch invalid inputs before attempting compilation\n"
    " - Clear error messages help users understand what files are acceptable\n"
    " - Centralized extension logic ensures consistent behavior across the compiler\n"
    " - Follows common compiler practice of validating input file types\n"
    " - Result type makes error handling explicit and composable\n"
).
-spec validate_extension(binary()) -> {ok, nil} | {error, binary()}.
validate_extension(Filename) ->
    case get_extension(Filename) of
        <<".c"/utf8>> ->
            {ok, nil};

        <<".h"/utf8>> ->
            {ok, nil};

        Ext ->
            {error,
                <<"Expected C source file with .c or .h extension, got: "/utf8,
                    Ext/binary>>}
    end.

-file("src/utils.gleam", 69).
?DOC(
    " Replace a file's extension with a new one, preserving the base name\n"
    "\n"
    " Extension replacement strategy:\n"
    " - Handle files without extensions by appending the new extension\n"
    " - For files with extensions, replace everything after the last dot\n"
    " - Preserve the full path and base filename structure\n"
    " - Work correctly with complex filenames (multiple dots, paths)\n"
    "\n"
    " Why this implementation:\n"
    " - Split-reverse-rebuild approach handles edge cases reliably\n"
    " - Works with paths containing directories and multiple dots\n"
    " - Safe fallback for files without extensions (just append)\n"
    " - Essential for compiler pipeline: source.c -> source.s -> executable\n"
    " - Preserves all filename components except the final extension\n"
).
-spec replace_extension(binary(), binary()) -> binary().
replace_extension(Filename, New_extension) ->
    case gleam@string:split(Filename, <<"."/utf8>>) of
        [Base] ->
            <<Base/binary, New_extension/binary>>;

        Parts ->
            case lists:reverse(Parts) of
                [_ | Rest] ->
                    <<(gleam@string:join(lists:reverse(Rest), <<"."/utf8>>))/binary,
                        New_extension/binary>>;

                [] ->
                    <<Filename/binary, New_extension/binary>>
            end
    end.

-file("src/utils.gleam", 95).
?DOC(
    " Remove the extension from a filename, keeping everything else\n"
    "\n"
    " Extension removal logic:\n"
    " - Remove everything from the last dot to the end of filename\n"
    " - Handle files without extensions gracefully (return unchanged)\n"
    " - Preserve directory paths and complex filename structures\n"
    " - Return the complete base name without any extension\n"
    "\n"
    " Why this function exists:\n"
    " - Needed for creating executable names from source files\n"
    " - Common file manipulation pattern in build systems\n"
    " - Safer than string manipulation with indices\n"
    " - Handles edge cases like hidden files (.bashrc) appropriately\n"
    " - Complements replace_extension for complete filename control\n"
).
-spec chop_extension(binary()) -> binary().
chop_extension(Filename) ->
    case gleam@string:split(Filename, <<"."/utf8>>) of
        [Base] ->
            Base;

        Parts ->
            case lists:reverse(Parts) of
                [_ | Rest] ->
                    gleam@string:join(lists:reverse(Rest), <<"."/utf8>>);

                [] ->
                    Filename
            end
    end.

-file("src/utils.gleam", 122).
?DOC(
    " Execute a system command with arguments and return success/failure\n"
    "\n"
    " Command execution strategy:\n"
    " - Use gleamyshell for cross-platform command execution\n"
    " - Check exit code to determine success (0) vs failure (non-zero)\n"
    " - Capture both stdout and stderr for error reporting\n"
    " - Provide detailed error messages including command, args, and output\n"
    "\n"
    " Why this design:\n"
    " - Abstracts away platform-specific command execution differences\n"
    " - Makes command failures explicit through Result type\n"
    " - Preserves all error information for debugging (exit code + output)\n"
    " - Follows Unix convention: exit code 0 = success, non-zero = failure\n"
    " - Enables easy chaining with other Result-returning functions\n"
    " - Used for preprocessing (gcc -E), assembly (gcc), and linking\n"
).
-spec run_command(binary(), list(binary())) -> {ok, nil} | {error, binary()}.
run_command(Cmd, Args) ->
    gleam_stdlib:print(
        <<<<<<<<"Running command: "/utf8, Cmd/binary>>/binary, " "/utf8>>/binary,
                (gleam@string:join(Args, <<" "/utf8>>))/binary>>/binary,
            "\n"/utf8>>
    ),
    case gleamyshell_ffi:execute(Cmd, <<"."/utf8>>, Args) of
        {ok, {command_output, 0, _}} ->
            {ok, nil};

        {ok, {command_output, Exit_code, Output}} ->
            {error,
                <<<<<<<<<<<<<<"Command failed: "/utf8, Cmd/binary>>/binary,
                                        " "/utf8>>/binary,
                                    (gleam@string:join(Args, <<" "/utf8>>))/binary>>/binary,
                                " (exit code: "/utf8>>/binary,
                            (gleam@string:inspect(Exit_code))/binary>>/binary,
                        ")\nOutput: "/utf8>>/binary,
                    Output/binary>>};

        {error, Reason} ->
            {error,
                <<<<<<<<<<"Command failed: "/utf8, Cmd/binary>>/binary,
                                " "/utf8>>/binary,
                            (gleam@string:join(Args, <<" "/utf8>>))/binary>>/binary,
                        ": "/utf8>>/binary,
                    Reason/binary>>}
    end.

-file("src/utils.gleam", 163).
?DOC(
    " Conditionally delete a file based on debug mode setting\n"
    "\n"
    " File cleanup logic:\n"
    " - In normal mode (debug=False): delete the file to keep workspace clean\n"
    " - In debug mode (debug=True): preserve file for inspection and debugging\n"
    " - Ignore deletion errors silently (file might not exist, permissions, etc.)\n"
    " - Always return Nil for consistent behavior regardless of success/failure\n"
    "\n"
    " Why conditional cleanup:\n"
    " - Debug mode allows developers to inspect intermediate files (.i, .s)\n"
    " - Normal mode keeps the workspace clean from temporary files\n"
    " - Silent error handling prevents cleanup failures from breaking compilation\n"
    " - Compiler should focus on core functionality, not file management edge cases\n"
    " - Matches behavior of professional compilers (gcc -save-temps, clang -v)\n"
).
-spec cleanup_file(binary(), boolean()) -> nil.
cleanup_file(File_path, Debug) ->
    case Debug of
        false ->
            _ = simplifile_erl:delete(File_path),
            nil;

        true ->
            nil
    end.

-file("src/utils.gleam", 188).
?DOC(
    " Execute a function with automatic file cleanup afterwards\n"
    "\n"
    " Resource management pattern:\n"
    " - Execute the provided callback function with the file path\n"
    " - Automatically clean up the file after callback completes\n"
    " - Cleanup happens regardless of callback success or failure\n"
    " - Return the callback's result unchanged\n"
    "\n"
    " Why this pattern (RAII-like behavior):\n"
    " - Ensures files are always cleaned up, preventing resource leaks\n"
    " - Eliminates duplicate cleanup code in success/error paths\n"
    " - Makes resource management automatic and error-proof\n"
    " - Follows functional programming principle of higher-order functions\n"
    " - Implements \"Resource Acquisition Is Initialization\" pattern for file management\n"
    " - Used in compiler pipeline to ensure intermediate files don't accumulate\n"
).
-spec with_cleanup(
    binary(),
    boolean(),
    fun((binary()) -> {ok, BIJ} | {error, binary()})
) -> {ok, BIJ} | {error, binary()}.
with_cleanup(File_path, Debug, Callback) ->
    Result = Callback(File_path),
    cleanup_file(File_path, Debug),
    Result.

-file("src/utils.gleam", 219).
?DOC(
    " Clean all intermediate and executable files generated from a source file\n"
    "\n"
    " Comprehensive cleanup strategy:\n"
    " - Remove preprocessed files (.i extension)\n"
    " - Remove assembly files (.s extension)\n"
    " - Remove object files (.o extension)\n"
    " - Remove executable files (no extension, same base name)\n"
    " - Always clean regardless of debug mode when explicitly requested\n"
    "\n"
    " File discovery logic:\n"
    " - Start with source file base name (remove .c or .h extension)\n"
    " - Generate all possible intermediate file names\n"
    " - Attempt to delete each file type that may have been generated\n"
    " - Silent failure for non-existent files (common and expected)\n"
    "\n"
    " Why this design:\n"
    " - Matches standard make clean behavior for build systems\n"
    " - Comprehensive cleanup prevents accumulation of build artifacts\n"
    " - Safe deletion (ignores non-existent files without errors)\n"
    " - Works with any source file name following compiler conventions\n"
    " - Essential for CI/CD and automated build environments\n"
).
-spec clean_project_files(binary()) -> nil.
clean_project_files(Src_file) ->
    Base_name = chop_extension(Src_file),
    Extensions_to_clean = [<<".s"/utf8>>, <<".o"/utf8>>],
    gleam@list:each(
        Extensions_to_clean,
        fun(Ext) ->
            File_to_clean = <<Base_name/binary, Ext/binary>>,
            _ = simplifile_erl:delete(File_to_clean),
            gleam_stdlib:println(<<"Cleaned: "/utf8, File_to_clean/binary>>)
        end
    ),
    _ = simplifile_erl:delete(Base_name),
    gleam_stdlib:println(<<"Cleaned: "/utf8, Base_name/binary>>).

-file("src/utils.gleam", 238).
?DOC(" Clean only the AST output file from parse mode\n").
-spec clean_ast_output() -> nil.
clean_ast_output() ->
    _ = simplifile_erl:delete(<<"ast_output.txt"/utf8>>),
    gleam_stdlib:println(<<"Cleaned: ast_output.txt"/utf8>>).

-file("src/utils.gleam", 244).
?DOC(" Clean only the test AST output file from tests\n").
-spec clean_test_ast_output() -> nil.
clean_test_ast_output() ->
    _ = simplifile_erl:delete(<<"ast_output_test.txt"/utf8>>),
    gleam_stdlib:println(<<"Cleaned: ast_output_test.txt"/utf8>>).
