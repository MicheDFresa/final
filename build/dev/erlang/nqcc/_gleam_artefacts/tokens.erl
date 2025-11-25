-module(tokens).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/tokens.gleam").
-export([token_defs/0]).
-export_type([token/0, token_def/0]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-type token() :: {identifier, binary()} |
    {constant, integer()} |
    k_w_int |
    k_w_return |
    k_w_void |
    open_paren |
    close_paren |
    open_brace |
    close_brace |
    semicolon |
    minus |
    tilde |
    plus |
    star |
    slash |
    percent |
    comment.

-type token_def() :: {token_def,
        gleam@regexp:regexp(),
        fun((binary()) -> token())}.

-file("src/tokens.gleam", 183).
?DOC(
    " Creates a converter function for tokens that match fixed strings\n"
    "\n"
    " For tokens like \"{\", \";\" that have a fixed string representation,\n"
    " we don't need to process the matched string - we know exactly which token it is.\n"
    " This function creates a converter that ignores the matched string and returns the token.\n"
    "\n"
    " Why this design:\n"
    " - Eliminates redundant string processing for known fixed tokens\n"
    " - Provides consistent interface with other converters (takes String, returns Token)\n"
    " - Follows OCaml pattern: let literal tok _s = tok\n"
    " - Enables reuse across different punctuation tokens\n"
).
-spec literal(token()) -> fun((binary()) -> token()).
literal(Token) ->
    fun(_) -> Token end.

-file("src/tokens.gleam", 199).
?DOC(
    " Convert matched identifier/keyword strings to appropriate tokens\n"
    "\n"
    " Keyword recognition strategy:\n"
    " - First check if the matched string is a reserved keyword\n"
    " - If it matches a keyword, return the specific keyword token\n"
    " - Otherwise, treat it as a user-defined identifier\n"
    "\n"
    " Why keywords are handled here instead of separate patterns:\n"
    " - Keywords and identifiers have identical lexical structure ([A-Za-z_][A-Za-z0-9_]*)\n"
    " - Separating them would require complex regex alternation\n"
    " - This approach is simpler and follows standard compiler design\n"
    " - Matches OCaml pattern: \"int\" -> T.KWInt | \"return\" -> T.KWReturn | other -> T.Identifier other\n"
).
-spec convert_identifier(binary()) -> token().
convert_identifier(S) ->
    case S of
        <<"int"/utf8>> ->
            k_w_int;

        <<"return"/utf8>> ->
            k_w_return;

        <<"void"/utf8>> ->
            k_w_void;

        Other ->
            {identifier, Other}
    end.

-file("src/tokens.gleam", 220).
?DOC(
    " Convert numeric string literals to integer constant tokens\n"
    "\n"
    " Number parsing approach:\n"
    " - Regex ensures we only get valid digit sequences ([0-9]+)\n"
    " - Use Gleam's built-in int.parse for actual conversion\n"
    " - Panic on parse failure since regex guarantees valid digits\n"
    "\n"
    " Why panic on parse error:\n"
    " - The regex [0-9]+ guarantees the string contains only digits\n"
    " - If int.parse fails on digit-only string, it's a system error, not user error\n"
    " - Panicking here indicates a bug in our lexer logic, not invalid input\n"
    " - Matches OCaml pattern: T.Constant (int_of_string s) which also fails on invalid input\n"
).
-spec convert_int(binary()) -> token().
convert_int(S) ->
    case gleam_stdlib:parse_int(S) of
        {ok, I} ->
            {constant, I};

        {error, _} ->
            erlang:error(#{gleam_error => panic,
                    message => <<"Invalid integer in convert_int"/utf8>>,
                    file => <<?FILEPATH/utf8>>,
                    module => <<"tokens"/utf8>>,
                    function => <<"convert_int"/utf8>>,
                    line => 223})
    end.

-file("src/tokens.gleam", 247).
?DOC(
    " Define all token patterns and their converters for the C language lexer\n"
    "\n"
    " Token definition strategy:\n"
    " - Each token has a regex pattern and a converter function\n"
    " - Patterns are anchored with \"^\" to match only at string start\n"
    " - Order doesn't matter here since we use longest-match disambiguation\n"
    " - All punctuation requires escaping in regex (e.g., \\\\( for literal \"(\")\n"
    "\n"
    " Why this approach:\n"
    " - Separates pattern definition from lexing algorithm (single responsibility)\n"
    " - Allows easy addition of new tokens without changing lexer logic\n"
    " - Regex compilation is done once at initialization, not per-token-match\n"
    " - Follows OCaml structure: let token_defs = [def pattern converter; ...]\n"
    " - Error propagation ensures any regex compilation failure is caught early\n"
    "\n"
    " Pattern explanations:\n"
    " - \"[A-Za-z_][A-Za-z0-9_]*\": Identifiers and keywords (C identifier rules)\n"
    " - \"[0-9]+\": Integer literals (simple integers only, no floats/hex/etc)\n"
    " - \"\\\\(\", \"\\\\)\", etc.: Punctuation (escaped for regex literal matching)\n"
    " - \"^\" prefix: Anchored matching ensures we only match at current position\n"
).
-spec token_defs() -> {ok, list(token_def())} | {error, nil}.
token_defs() ->
    Def = fun(Re_str, Converter) ->
        case gleam@regexp:from_string(<<"^"/utf8, Re_str/binary>>) of
            {ok, Re} ->
                {ok, {token_def, Re, Converter}};

            {error, _} ->
                {error, nil}
        end
    end,
    gleam@result:'try'(
        Def(<<"[A-Za-z_][A-Za-z0-9_]*"/utf8>>, fun convert_identifier/1),
        fun(Identifier_def) ->
            gleam@result:'try'(
                Def(<<"[0-9]+"/utf8>>, fun convert_int/1),
                fun(Constant_def) ->
                    gleam@result:'try'(
                        Def(<<"\\("/utf8>>, literal(open_paren)),
                        fun(Open_paren_def) ->
                            gleam@result:'try'(
                                Def(<<"\\)"/utf8>>, literal(close_paren)),
                                fun(Close_paren_def) ->
                                    gleam@result:'try'(
                                        Def(<<"\\{"/utf8>>, literal(open_brace)),
                                        fun(Open_brace_def) ->
                                            gleam@result:'try'(
                                                Def(
                                                    <<"\\}"/utf8>>,
                                                    literal(close_brace)
                                                ),
                                                fun(Close_brace_def) ->
                                                    gleam@result:'try'(
                                                        Def(
                                                            <<";"/utf8>>,
                                                            literal(semicolon)
                                                        ),
                                                        fun(Semicolon_def) ->
                                                            gleam@result:'try'(
                                                                Def(
                                                                    <<"-"/utf8>>,
                                                                    literal(
                                                                        minus
                                                                    )
                                                                ),
                                                                fun(Minus_def) ->
                                                                    gleam@result:'try'(
                                                                        Def(
                                                                            <<"~"/utf8>>,
                                                                            literal(
                                                                                tilde
                                                                            )
                                                                        ),
                                                                        fun(
                                                                            Tilde_def
                                                                        ) ->
                                                                            gleam@result:'try'(
                                                                                Def(
                                                                                    <<"\\+"/utf8>>,
                                                                                    literal(
                                                                                        plus
                                                                                    )
                                                                                ),
                                                                                fun(
                                                                                    Plus_def
                                                                                ) ->
                                                                                    gleam@result:'try'(
                                                                                        Def(
                                                                                            <<"\\*"/utf8>>,
                                                                                            literal(
                                                                                                star
                                                                                            )
                                                                                        ),
                                                                                        fun(
                                                                                            Star_def
                                                                                        ) ->
                                                                                            gleam@result:'try'(
                                                                                                Def(
                                                                                                    <<"\\/"/utf8>>,
                                                                                                    literal(
                                                                                                        slash
                                                                                                    )
                                                                                                ),
                                                                                                fun(
                                                                                                    Slash_def
                                                                                                ) ->
                                                                                                    gleam@result:'try'(
                                                                                                        Def(
                                                                                                            <<"%"/utf8>>,
                                                                                                            literal(
                                                                                                                percent
                                                                                                            )
                                                                                                        ),
                                                                                                        fun(
                                                                                                            Percent_def
                                                                                                        ) ->
                                                                                                            gleam@result:'try'(
                                                                                                                Def(
                                                                                                                    <<"//.*"/utf8>>,
                                                                                                                    literal(
                                                                                                                        comment
                                                                                                                    )
                                                                                                                ),
                                                                                                                fun(
                                                                                                                    Comment_def
                                                                                                                ) ->
                                                                                                                    {ok,
                                                                                                                        [Identifier_def,
                                                                                                                            Constant_def,
                                                                                                                            Open_paren_def,
                                                                                                                            Close_paren_def,
                                                                                                                            Open_brace_def,
                                                                                                                            Close_brace_def,
                                                                                                                            Semicolon_def,
                                                                                                                            Minus_def,
                                                                                                                            Tilde_def,
                                                                                                                            Plus_def,
                                                                                                                            Star_def,
                                                                                                                            Slash_def,
                                                                                                                            Percent_def,
                                                                                                                            Comment_def]}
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
                    )
                end
            )
        end
    ).
