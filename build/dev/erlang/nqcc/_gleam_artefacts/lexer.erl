-module(lexer).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/lexer.gleam").
-export([lex/1]).
-export_type([lex_error/0, match_def/0]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-type lex_error() :: {lex_error, binary()}.

-type match_def() :: {match_def, binary(), tokens:token_def()}.

-file("src/lexer.gleam", 136).
?DOC(
    " Attempt to match a single token definition against the input string\n"
    "\n"
    " Implementation details:\n"
    " - Uses regexp.scan which finds matches starting from position 0\n"
    " - Token regexes are anchored with \"^\" prefix (done in token_defs)\n"
    " - Only cares about the first match (pattern at start of input)\n"
    " - Returns MatchDef to preserve both the matched text and the token definition\n"
    "\n"
    " Why this design:\n"
    " - Anchored matching ensures we only match at current position, not anywhere in string\n"
    " - Returning MatchDef allows longest-match comparison later\n"
    " - Error(Nil) on no match integrates cleanly with list.filter_map\n"
    " - Separates pattern matching from token conversion (single responsibility)\n"
).
-spec find_match(binary(), tokens:token_def()) -> {ok, match_def()} |
    {error, nil}.
find_match(Input, Token_def) ->
    case gleam@regexp:scan(erlang:element(2, Token_def), Input) of
        [{match, Matched_text, _} | _] ->
            {ok, {match_def, Matched_text, Token_def}};

        [] ->
            {error, nil}
    end.

-file("src/lexer.gleam", 157).
?DOC(
    " Count leading whitespace characters for automatic whitespace skipping\n"
    "\n"
    " Whitespace handling strategy:\n"
    " - Most programming languages treat whitespace as token separators, not tokens\n"
    " - We skip whitespace automatically rather than creating whitespace tokens\n"
    " - Returns character count so caller can advance input by exact amount\n"
    " - Uses \\\\s+ regex to match all Unicode whitespace (spaces, tabs, newlines)\n"
    "\n"
    " Why return Error on no whitespace:\n"
    " - Allows clean integration with case analysis in main lexer\n"
    " - Distinguishes \"no whitespace\" from \"whitespace found\"\n"
    " - Enables the pattern: match whitespace with Ok(count) -> skip, Error -> try tokens\n"
    " - Follows OCaml pattern: match count_leading_ws with Some count -> ... | None -> ...\n"
).
-spec count_leading_ws(binary()) -> {ok, integer()} | {error, nil}.
count_leading_ws(Input) ->
    case gleam@regexp:from_string(<<"^\\s+"/utf8>>) of
        {ok, Ws_regex} ->
            case gleam@regexp:scan(Ws_regex, Input) of
                [{match, Ws_text, _} | _] ->
                    {ok, string:length(Ws_text)};

                [] ->
                    {error, nil}
            end;

        {error, _} ->
            {error, nil}
    end.

-file("src/lexer.gleam", 188).
?DOC(
    " Implement longest-match disambiguation for overlapping token patterns\n"
    "\n"
    " Longest-match rule explanation:\n"
    " - When multiple tokens can match at the same position, choose the longest\n"
    " - Essential for handling cases like:\n"
    "   * \"return\" should be KWReturn, not Identifier(\"r\") + error\n"
    "   * \"123\" should be Constant(123), not Constant(1) + Constant(23)\n"
    "   * \">=\" should be GreaterEqual, not Greater + Equal (if we had those tokens)\n"
    "\n"
    " Implementation approach:\n"
    " - Uses fold to find maximum by length comparison\n"
    " - Prefers first match in case of ties (deterministic behavior)\n"
    " - Returns Error only for empty list (defensive programming)\n"
    "\n"
    " Why this matters:\n"
    " - Standard behavior expected in all lexers/tokenizers\n"
    " - Prevents ambiguous tokenization that would confuse the parser\n"
    " - Matches OCaml's ListUtil.max with custom comparison function\n"
    " - Ensures greedy matching behavior (longest possible token wins)\n"
).
-spec find_longest_match(list(match_def())) -> {ok, match_def()} | {error, nil}.
find_longest_match(Matches) ->
    case Matches of
        [] ->
            {error, nil};

        [First | Rest] ->
            Compare_match_lengths = fun(M1, M2) ->
                case string:length(erlang:element(2, M1)) >= string:length(
                    erlang:element(2, M2)
                ) of
                    true ->
                        M1;

                    false ->
                        M2
                end
            end,
            {ok, gleam@list:fold(Rest, First, Compare_match_lengths)}
    end.

-file("src/lexer.gleam", 67).
?DOC(
    " Core recursive lexing function that mirrors the OCaml implementation exactly\n"
    "\n"
    " Algorithm:\n"
    " 1. Base case: empty input → return empty token list\n"
    " 2. Skip leading whitespace (languages typically ignore whitespace)\n"
    " 3. Find all possible token matches at current position\n"
    " 4. Use longest-match disambiguation (standard in lexer design)\n"
    " 5. Convert match to token and recursively lex remainder\n"
    "\n"
    " Why this approach:\n"
    " - Recursive structure naturally handles variable-length input\n"
    " - Whitespace skipping prevents tokens from being split by spaces\n"
    " - Longest-match ensures \"int\" is parsed as keyword, not identifier \"i\" + \"nt\"\n"
    " - Early return on empty input avoids unnecessary processing\n"
    " - Error propagation preserves exact failure location for debugging\n"
).
-spec lex_recursive(binary(), list(tokens:token_def())) -> {ok,
        list(tokens:token())} |
    {error, binary()}.
lex_recursive(Input, Defs) ->
    case Input of
        <<""/utf8>> ->
            {ok, []};

        _ ->
            case count_leading_ws(Input) of
                {ok, Ws_count} ->
                    lex_recursive(
                        gleam@string:drop_start(Input, Ws_count),
                        Defs
                    );

                {error, _} ->
                    Matches = gleam@list:filter_map(
                        Defs,
                        fun(Token_def) -> find_match(Input, Token_def) end
                    ),
                    case Matches of
                        [] ->
                            {error,
                                <<"Unexpected character at: "/utf8,
                                    (gleam@string:slice(Input, 0, 10))/binary>>};

                        _ ->
                            case find_longest_match(Matches) of
                                {error, _} ->
                                    {error, <<"No valid match found"/utf8>>};

                                {ok, Longest_match} ->
                                    Converter = erlang:element(
                                        3,
                                        erlang:element(3, Longest_match)
                                    ),
                                    Matching_substring = erlang:element(
                                        2,
                                        Longest_match
                                    ),
                                    Next_tok = Converter(Matching_substring),
                                    Remaining = gleam@string:drop_start(
                                        Input,
                                        string:length(
                                            erlang:element(2, Longest_match)
                                        )
                                    ),
                                    case lex_recursive(Remaining, Defs) of
                                        {ok, Rest_tokens} ->
                                            {ok, [Next_tok | Rest_tokens]};

                                        {error, Err} ->
                                            {error, Err}
                                    end
                            end
                    end
            end
    end.

-file("src/lexer.gleam", 32).
?DOC(
    " Main entry point for lexical analysis\n"
    " Follows the OCaml lexer structure: initialize token definitions, then recursively lex\n"
    "\n"
    " Why this design:\n"
    " - Separates token definition initialization from the core lexing algorithm\n"
    " - Handles the case where regex compilation fails (defensive programming)\n"
    " - Converts internal error strings to proper LexError types for the public API\n"
    " - Follows functional programming principle of making errors explicit via Result types\n"
).
-spec lex(binary()) -> {ok, list(tokens:token())} | {error, lex_error()}.
lex(Input) ->
    case tokens:token_defs() of
        {ok, Defs} ->
            case lex_recursive(Input, Defs) of
                {ok, Tokens} ->
                    Filtered = gleam@list:filter(Tokens, fun(T) -> case T of
                                comment ->
                                    false;

                                _ ->
                                    true
                            end end),
                    {ok, Filtered};

                {error, Err} ->
                    {error, {lex_error, Err}}
            end;

        {error, _} ->
            {error,
                {lex_error, <<"Failed to initialize token definitions"/utf8>>}}
    end.
