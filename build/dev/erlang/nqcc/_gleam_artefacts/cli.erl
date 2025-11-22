-module(cli).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/cli.gleam").
-export([run_app/1, parse_config/8, create_app/1]).
-export_type([config/0]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-type config() :: {config,
        settings:stage(),
        settings:platform(),
        boolean(),
        boolean(),
        binary()}.

-file("src/cli.gleam", 81).
?DOC(
    " Execute the CLI application with command line arguments\n"
    "\n"
    " Application execution strategy:\n"
    " - Load arguments from the system's command line interface\n"
    " - Pass arguments to glint for parsing and command dispatch\n"
    " - Handle all argument parsing errors through glint's error system\n"
    " - Provide clean separation between app creation and execution\n"
    "\n"
    " Why separate from create_app:\n"
    " - Enables testing with different argument sets\n"
    " - Clean separation of app configuration vs execution\n"
    " - Makes argument source explicit (system vs test data)\n"
    " - Follows single responsibility principle\n"
    " - Enables reuse of same app with different argument sources\n"
).
-spec run_app(glint:glint(nil)) -> nil.
run_app(App) ->
    glint:run(App, erlang:element(4, argv:load())).

-file("src/cli.gleam", 249).
?DOC(
    " Convert raw CLI flags into structured configuration with validation\n"
    "\n"
    " Configuration parsing strategy:\n"
    " - Resolve stage priority when multiple stage flags are provided\n"
    " - Validate platform string against supported targets\n"
    " - Preserve all other settings as-is (object, src_file)\n"
    " - Return detailed error messages for invalid combinations\n"
    "\n"
    " Stage resolution logic:\n"
    " - Priority order: lex > parse > codegen > assembly > executable\n"
    " - Earlier stages take precedence when multiple flags are specified\n"
    " - Default to executable when no stage flags are provided\n"
    " - Matches standard compiler behavior (early exit on first stage flag)\n"
    "\n"
    " Why this priority system:\n"
    " - Users expect --lex to override --parse (more specific wins)\n"
    " - Allows users to add flags without changing behavior\n"
    " - Provides predictable behavior regardless of flag order\n"
    " - Follows principle of least surprise for command line tools\n"
    " - Enables scripts to safely add compilation stage flags\n"
    "\n"
    " Platform validation approach:\n"
    " - Explicit whitelist of supported platforms\n"
    " - Clear error messages for unsupported platforms\n"
    " - Case-sensitive matching for consistency\n"
    " - Room for future platform additions\n"
).
-spec parse_config(
    boolean(),
    boolean(),
    boolean(),
    boolean(),
    boolean(),
    boolean(),
    binary(),
    binary()
) -> {ok, config()} | {error, binary()}.
parse_config(Lex, Parse, Codegen, Assembly, Object, Clean, Target_str, Src_file) ->
    Stage = case {Lex, Parse, Codegen, Assembly, Object} of
        {true, _, _, _, _} ->
            lex;

        {false, true, _, _, _} ->
            parse;

        {false, false, true, _, _} ->
            codegen;

        {false, false, false, true, _} ->
            assembly;

        {false, false, false, false, true} ->
            object;

        {false, false, false, false, false} ->
            executable
    end,
    gleam@result:'try'(case Target_str of
            <<"linux"/utf8>> ->
                {ok, linux};

            <<"osx"/utf8>> ->
                {ok, o_s_x};

            _ ->
                {error,
                    <<<<"Invalid platform: "/utf8, Target_str/binary>>/binary,
                        ". Use 'linux' or 'osx'"/utf8>>}
        end, fun(Platform) ->
            {ok, {config, Stage, Platform, Object, Clean, Src_file}}
        end).

-file("src/cli.gleam", 106).
?DOC(
    " Define the main compiler command with all flags and argument parsing\n"
    "\n"
    " Command definition strategy:\n"
    " - Require at least one unnamed argument (the source file)\n"
    " - Define all compilation control flags with defaults and help text\n"
    " - Use glint's flag system for automatic validation and help generation\n"
    " - Parse flags into structured configuration for business logic\n"
    "\n"
    " Flag design rationale:\n"
    " - Boolean flags for compilation stages (--lex, --parse, --codegen, -s, --object)\n"
    " - Stage flags are mutually exclusive with priority order\n"
    " - Object flag (--object) for separate compilation without linking\n"
    " - Target platform flag for cross-compilation support\n"
    " - Short names (-s) for commonly used flags\n"
    "\n"
    " Why this flag structure:\n"
    " - Matches standard compiler interfaces (gcc, clang)\n"
    " - Progressive stages allow debugging compilation pipeline\n"
    " - Platform targeting enables cross-compilation\n"
    " - Object generation supports separate compilation workflow\n"
    " - Follows Unix command line conventions\n"
).
-spec nqcc_command(fun((config()) -> nil)) -> glint:command(nil).
nqcc_command(Command_handler) ->
    glint:command_help(
        <<"A C compiler written in Gleam"/utf8>>,
        fun() ->
            glint:unnamed_args(
                {min_args, 1},
                fun() ->
                    glint:flag(
                        begin
                            _pipe = glint:bool_flag(<<"lex"/utf8>>),
                            _pipe@1 = glint:flag_default(_pipe, false),
                            glint:flag_help(
                                _pipe@1,
                                <<"Run the lexer only"/utf8>>
                            )
                        end,
                        fun(Lex_flag) ->
                            glint:flag(
                                begin
                                    _pipe@2 = glint:bool_flag(<<"parse"/utf8>>),
                                    _pipe@3 = glint:flag_default(_pipe@2, false),
                                    glint:flag_help(
                                        _pipe@3,
                                        <<"Run the lexer and parser only"/utf8>>
                                    )
                                end,
                                fun(Parse_flag) ->
                                    glint:flag(
                                        begin
                                            _pipe@4 = glint:bool_flag(
                                                <<"codegen"/utf8>>
                                            ),
                                            _pipe@5 = glint:flag_default(
                                                _pipe@4,
                                                false
                                            ),
                                            glint:flag_help(
                                                _pipe@5,
                                                <<"Run through code generation but stop before emitting assembly"/utf8>>
                                            )
                                        end,
                                        fun(Codegen_flag) ->
                                            glint:flag(
                                                begin
                                                    _pipe@6 = glint:bool_flag(
                                                        <<"s"/utf8>>
                                                    ),
                                                    _pipe@7 = glint:flag_default(
                                                        _pipe@6,
                                                        false
                                                    ),
                                                    glint:flag_help(
                                                        _pipe@7,
                                                        <<"Stop before assembling (keep .s file)"/utf8>>
                                                    )
                                                end,
                                                fun(Assembly_flag) ->
                                                    glint:flag(
                                                        begin
                                                            _pipe@8 = glint:bool_flag(
                                                                <<"object"/utf8>>
                                                            ),
                                                            _pipe@9 = glint:flag_default(
                                                                _pipe@8,
                                                                false
                                                            ),
                                                            glint:flag_help(
                                                                _pipe@9,
                                                                <<"Generate object file (.o) without linking"/utf8>>
                                                            )
                                                        end,
                                                        fun(Object_flag) ->
                                                            glint:flag(
                                                                begin
                                                                    _pipe@10 = glint:bool_flag(
                                                                        <<"clean"/utf8>>
                                                                    ),
                                                                    _pipe@11 = glint:flag_default(
                                                                        _pipe@10,
                                                                        false
                                                                    ),
                                                                    glint:flag_help(
                                                                        _pipe@11,
                                                                        <<"Clean intermediate (.s, .o) and executable files"/utf8>>
                                                                    )
                                                                end,
                                                                fun(Clean_flag) ->
                                                                    glint:flag(
                                                                        begin
                                                                            _pipe@12 = glint:bool_flag(
                                                                                <<"clean-ast"/utf8>>
                                                                            ),
                                                                            _pipe@13 = glint:flag_default(
                                                                                _pipe@12,
                                                                                false
                                                                            ),
                                                                            glint:flag_help(
                                                                                _pipe@13,
                                                                                <<"Clean AST output file (ast_output.txt)"/utf8>>
                                                                            )
                                                                        end,
                                                                        fun(
                                                                            Clean_ast_flag
                                                                        ) ->
                                                                            glint:flag(
                                                                                begin
                                                                                    _pipe@14 = glint:bool_flag(
                                                                                        <<"clean-test-ast"/utf8>>
                                                                                    ),
                                                                                    _pipe@15 = glint:flag_default(
                                                                                        _pipe@14,
                                                                                        false
                                                                                    ),
                                                                                    glint:flag_help(
                                                                                        _pipe@15,
                                                                                        <<"Clean test AST output file (ast_output_test.txt)"/utf8>>
                                                                                    )
                                                                                end,
                                                                                fun(
                                                                                    Clean_test_ast_flag
                                                                                ) ->
                                                                                    glint:flag(
                                                                                        begin
                                                                                            _pipe@16 = glint:string_flag(
                                                                                                <<"target"/utf8>>
                                                                                            ),
                                                                                            _pipe@17 = glint:flag_default(
                                                                                                _pipe@16,
                                                                                                <<"osx"/utf8>>
                                                                                            ),
                                                                                            glint:flag_help(
                                                                                                _pipe@17,
                                                                                                <<"Choose target platform (linux, osx)"/utf8>>
                                                                                            )
                                                                                        end,
                                                                                        fun(
                                                                                            Target_opt
                                                                                        ) ->
                                                                                            glint:command(
                                                                                                fun(
                                                                                                    _,
                                                                                                    Args,
                                                                                                    Flags
                                                                                                ) ->
                                                                                                    Lex@1 = case Lex_flag(
                                                                                                        Flags
                                                                                                    ) of
                                                                                                        {ok,
                                                                                                            Lex} -> Lex;
                                                                                                        _assert_fail ->
                                                                                                            erlang:error(
                                                                                                                    #{gleam_error => let_assert,
                                                                                                                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                                                                                                                        file => <<?FILEPATH/utf8>>,
                                                                                                                        module => <<"cli"/utf8>>,
                                                                                                                        function => <<"nqcc_command"/utf8>>,
                                                                                                                        line => 168,
                                                                                                                        value => _assert_fail,
                                                                                                                        start => 6017,
                                                                                                                        'end' => 6053,
                                                                                                                        pattern_start => 6028,
                                                                                                                        pattern_end => 6035}
                                                                                                                )
                                                                                                    end,
                                                                                                    Parse@1 = case Parse_flag(
                                                                                                        Flags
                                                                                                    ) of
                                                                                                        {ok,
                                                                                                            Parse} -> Parse;
                                                                                                        _assert_fail@1 ->
                                                                                                            erlang:error(
                                                                                                                    #{gleam_error => let_assert,
                                                                                                                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                                                                                                                        file => <<?FILEPATH/utf8>>,
                                                                                                                        module => <<"cli"/utf8>>,
                                                                                                                        function => <<"nqcc_command"/utf8>>,
                                                                                                                        line => 169,
                                                                                                                        value => _assert_fail@1,
                                                                                                                        start => 6056,
                                                                                                                        'end' => 6096,
                                                                                                                        pattern_start => 6067,
                                                                                                                        pattern_end => 6076}
                                                                                                                )
                                                                                                    end,
                                                                                                    Codegen@1 = case Codegen_flag(
                                                                                                        Flags
                                                                                                    ) of
                                                                                                        {ok,
                                                                                                            Codegen} -> Codegen;
                                                                                                        _assert_fail@2 ->
                                                                                                            erlang:error(
                                                                                                                    #{gleam_error => let_assert,
                                                                                                                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                                                                                                                        file => <<?FILEPATH/utf8>>,
                                                                                                                        module => <<"cli"/utf8>>,
                                                                                                                        function => <<"nqcc_command"/utf8>>,
                                                                                                                        line => 170,
                                                                                                                        value => _assert_fail@2,
                                                                                                                        start => 6099,
                                                                                                                        'end' => 6143,
                                                                                                                        pattern_start => 6110,
                                                                                                                        pattern_end => 6121}
                                                                                                                )
                                                                                                    end,
                                                                                                    Assembly@1 = case Assembly_flag(
                                                                                                        Flags
                                                                                                    ) of
                                                                                                        {ok,
                                                                                                            Assembly} -> Assembly;
                                                                                                        _assert_fail@3 ->
                                                                                                            erlang:error(
                                                                                                                    #{gleam_error => let_assert,
                                                                                                                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                                                                                                                        file => <<?FILEPATH/utf8>>,
                                                                                                                        module => <<"cli"/utf8>>,
                                                                                                                        function => <<"nqcc_command"/utf8>>,
                                                                                                                        line => 171,
                                                                                                                        value => _assert_fail@3,
                                                                                                                        start => 6146,
                                                                                                                        'end' => 6192,
                                                                                                                        pattern_start => 6157,
                                                                                                                        pattern_end => 6169}
                                                                                                                )
                                                                                                    end,
                                                                                                    Object@1 = case Object_flag(
                                                                                                        Flags
                                                                                                    ) of
                                                                                                        {ok,
                                                                                                            Object} -> Object;
                                                                                                        _assert_fail@4 ->
                                                                                                            erlang:error(
                                                                                                                    #{gleam_error => let_assert,
                                                                                                                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                                                                                                                        file => <<?FILEPATH/utf8>>,
                                                                                                                        module => <<"cli"/utf8>>,
                                                                                                                        function => <<"nqcc_command"/utf8>>,
                                                                                                                        line => 172,
                                                                                                                        value => _assert_fail@4,
                                                                                                                        start => 6195,
                                                                                                                        'end' => 6237,
                                                                                                                        pattern_start => 6206,
                                                                                                                        pattern_end => 6216}
                                                                                                                )
                                                                                                    end,
                                                                                                    Clean@1 = case Clean_flag(
                                                                                                        Flags
                                                                                                    ) of
                                                                                                        {ok,
                                                                                                            Clean} -> Clean;
                                                                                                        _assert_fail@5 ->
                                                                                                            erlang:error(
                                                                                                                    #{gleam_error => let_assert,
                                                                                                                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                                                                                                                        file => <<?FILEPATH/utf8>>,
                                                                                                                        module => <<"cli"/utf8>>,
                                                                                                                        function => <<"nqcc_command"/utf8>>,
                                                                                                                        line => 173,
                                                                                                                        value => _assert_fail@5,
                                                                                                                        start => 6240,
                                                                                                                        'end' => 6280,
                                                                                                                        pattern_start => 6251,
                                                                                                                        pattern_end => 6260}
                                                                                                                )
                                                                                                    end,
                                                                                                    Clean_ast@1 = case Clean_ast_flag(
                                                                                                        Flags
                                                                                                    ) of
                                                                                                        {ok,
                                                                                                            Clean_ast} -> Clean_ast;
                                                                                                        _assert_fail@6 ->
                                                                                                            erlang:error(
                                                                                                                    #{gleam_error => let_assert,
                                                                                                                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                                                                                                                        file => <<?FILEPATH/utf8>>,
                                                                                                                        module => <<"cli"/utf8>>,
                                                                                                                        function => <<"nqcc_command"/utf8>>,
                                                                                                                        line => 174,
                                                                                                                        value => _assert_fail@6,
                                                                                                                        start => 6283,
                                                                                                                        'end' => 6331,
                                                                                                                        pattern_start => 6294,
                                                                                                                        pattern_end => 6307}
                                                                                                                )
                                                                                                    end,
                                                                                                    Clean_test_ast@1 = case Clean_test_ast_flag(
                                                                                                        Flags
                                                                                                    ) of
                                                                                                        {ok,
                                                                                                            Clean_test_ast} -> Clean_test_ast;
                                                                                                        _assert_fail@7 ->
                                                                                                            erlang:error(
                                                                                                                    #{gleam_error => let_assert,
                                                                                                                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                                                                                                                        file => <<?FILEPATH/utf8>>,
                                                                                                                        module => <<"cli"/utf8>>,
                                                                                                                        function => <<"nqcc_command"/utf8>>,
                                                                                                                        line => 175,
                                                                                                                        value => _assert_fail@7,
                                                                                                                        start => 6334,
                                                                                                                        'end' => 6392,
                                                                                                                        pattern_start => 6345,
                                                                                                                        pattern_end => 6363}
                                                                                                                )
                                                                                                    end,
                                                                                                    Target_str@1 = case Target_opt(
                                                                                                        Flags
                                                                                                    ) of
                                                                                                        {ok,
                                                                                                            Target_str} -> Target_str;
                                                                                                        _assert_fail@8 ->
                                                                                                            erlang:error(
                                                                                                                    #{gleam_error => let_assert,
                                                                                                                        message => <<"Pattern match failed, no pattern matched the value."/utf8>>,
                                                                                                                        file => <<?FILEPATH/utf8>>,
                                                                                                                        module => <<"cli"/utf8>>,
                                                                                                                        function => <<"nqcc_command"/utf8>>,
                                                                                                                        line => 176,
                                                                                                                        value => _assert_fail@8,
                                                                                                                        start => 6395,
                                                                                                                        'end' => 6440,
                                                                                                                        pattern_start => 6406,
                                                                                                                        pattern_end => 6420}
                                                                                                                )
                                                                                                    end,
                                                                                                    case Args of
                                                                                                        [] ->
                                                                                                            gleam_stdlib:println(
                                                                                                                <<"Error: No source file provided"/utf8>>
                                                                                                            );

                                                                                                        [Src_file |
                                                                                                            _] ->
                                                                                                            case Clean_ast@1 of
                                                                                                                true ->
                                                                                                                    _ = simplifile_erl:delete(
                                                                                                                        <<"ast_output.txt"/utf8>>
                                                                                                                    ),
                                                                                                                    gleam_stdlib:println(
                                                                                                                        <<"Cleaned: ast_output.txt"/utf8>>
                                                                                                                    );

                                                                                                                false ->
                                                                                                                    case Clean_test_ast@1 of
                                                                                                                        true ->
                                                                                                                            _ = simplifile_erl:delete(
                                                                                                                                <<"ast_output_test.txt"/utf8>>
                                                                                                                            ),
                                                                                                                            gleam_stdlib:println(
                                                                                                                                <<"Cleaned: ast_output_test.txt"/utf8>>
                                                                                                                            );

                                                                                                                        false ->
                                                                                                                            case parse_config(
                                                                                                                                Lex@1,
                                                                                                                                Parse@1,
                                                                                                                                Codegen@1,
                                                                                                                                Assembly@1,
                                                                                                                                Object@1,
                                                                                                                                Clean@1,
                                                                                                                                Target_str@1,
                                                                                                                                Src_file
                                                                                                                            ) of
                                                                                                                                {ok,
                                                                                                                                    Config} ->
                                                                                                                                    Command_handler(
                                                                                                                                        Config
                                                                                                                                    );

                                                                                                                                {error,
                                                                                                                                    E} ->
                                                                                                                                    gleam_stdlib:println(
                                                                                                                                        <<"Error: "/utf8,
                                                                                                                                            E/binary>>
                                                                                                                                    )
                                                                                                                            end
                                                                                                                    end
                                                                                                            end
                                                                                                    end
                                                                                                end
                                                                                            )
                                                                                        end
                                                                                    )
                                                                                end
                                                                            )
                                                                        end
                                                                    )
                                                                end
                                                            )
                                                        end
                                                    )
                                                end
                                            )
                                        end
                                    )
                                end
                            )
                        end
                    )
                end
            )
        end
    ).

-file("src/cli.gleam", 60).
?DOC(
    " Create the CLI application with proper command structure and help\n"
    "\n"
    " Application setup strategy:\n"
    " - Use glint library for professional CLI argument parsing\n"
    " - Configure application name for help messages and error output\n"
    " - Enable automatic help generation with formatting\n"
    " - Register main command handler with dependency injection\n"
    "\n"
    " Dependency injection approach:\n"
    " - Accept command_handler function to decouple CLI from business logic\n"
    " - Enables different handlers for testing vs production\n"
    " - Makes the CLI framework reusable across different execution contexts\n"
    " - Follows inversion of control principle\n"
    "\n"
    " Why glint library:\n"
    " - Professional CLI parsing with validation and help generation\n"
    " - Handles edge cases in argument parsing automatically\n"
    " - Provides consistent error messages and user experience\n"
    " - Supports complex flag combinations and validation\n"
    " - Standard library in Gleam ecosystem for CLI applications\n"
).
-spec create_app(fun((config()) -> nil)) -> glint:glint(nil).
create_app(Command_handler) ->
    _pipe = glint:new(),
    _pipe@1 = glint:with_name(_pipe, <<"nqcc"/utf8>>),
    _pipe@2 = glint:pretty_help(_pipe@1, glint:default_pretty_help()),
    glint:add(_pipe@2, [], nqcc_command(Command_handler)).
