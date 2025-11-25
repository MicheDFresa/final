-module(parser).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/parser.gleam").
-export([parse/1]).
-export_type([parse_error/0, token_stream/0]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-type parse_error() :: {parse_error, binary()} | unexpected_end_of_input.

-type token_stream() :: {token_stream, list(tokens:token()), integer()}.

-file("src/parser.gleam", 350).
-spec operator_bp(tokens:token()) -> {ok,
        {ast:binary_op(), integer(), integer()}} |
    {error, nil}.
operator_bp(Tok) ->
    case Tok of
        star ->
            {ok, {multiply, 3, 4}};

        slash ->
            {ok, {divide, 3, 4}};

        percent ->
            {ok, {remainder, 3, 4}};

        plus ->
            {ok, {add, 2, 3}};

        minus ->
            {ok, {subtract, 2, 3}};

        _ ->
            {error, nil}
    end.

-file("src/parser.gleam", 553).
?DOC(
    " Consume single token from stream and advance position\n"
    "\n"
    " Token consumption strategy:\n"
    " - Remove first token from token list immutably\n"
    " - Advance position counter for error reporting\n"
    " - Return consumed token and updated stream state\n"
    " - Handle end-of-input condition gracefully\n"
    "\n"
    " Stream state management:\n"
    " - Creates new TokenStream with remaining tokens\n"
    " - Increments position counter for accurate error locations\n"
    " - Preserves immutability for functional parsing approach\n"
    " - Enables backtracking and lookahead parsing techniques\n"
    "\n"
    " End-of-input handling:\n"
    " - Empty token list generates UnexpectedEndOfInput error\n"
    " - Distinguishes premature end from other parsing errors\n"
    " - Helps identify incomplete source code issues\n"
    " - Enables specific error recovery for missing tokens\n"
    "\n"
    " Why immutable stream approach:\n"
    " - Functional programming style with no side effects\n"
    " - Enables parser combinators and composable parsing\n"
    " - Safe for concurrent parsing and backtracking\n"
    " - Clear state transitions make debugging easier\n"
    "\n"
    " Return value structure:\n"
    " - Tuple of (consumed_token, updated_stream)\n"
    " - Consumed token available for immediate pattern matching\n"
    " - Updated stream passed to subsequent parsing functions\n"
    " - Result type makes consumption failure explicit\n"
    "\n"
    " Usage pattern:\n"
    " - Foundation for all other token consumption functions\n"
    " - Used by expect_token, parse_identifier, parse_integer\n"
    " - Enables sequential token processing through parser\n"
    " - Central point for stream state management\n"
).
-spec take_token(token_stream()) -> {ok, {tokens:token(), token_stream()}} |
    {error, parse_error()}.
take_token(Stream) ->
    case erlang:element(2, Stream) of
        [] ->
            {error, unexpected_end_of_input};

        [Head | Tail] ->
            {ok, {Head, {token_stream, Tail, erlang:element(3, Stream) + 1}}}
    end.

-file("src/parser.gleam", 393).
?DOC(
    " Parse integer constant expression - literal numeric values\n"
    "\n"
    " Integer parsing strategy:\n"
    " - Consume single Constant token from token stream\n"
    " - Convert token value directly to AST Constant expression\n"
    " - Validate token type and provide clear error messages\n"
    " - Handle end-of-input gracefully through token stream\n"
    "\n"
    " Token-to-AST mapping:\n"
    " - tokens.Constant(i) → ast.Constant(i)\n"
    " - Direct value transfer preserves numeric literals\n"
    " - No computation or transformation required\n"
    " - Maintains source code integer values precisely\n"
    "\n"
    " Error handling:\n"
    " - Wrong token type generates descriptive error message\n"
    " - Shows expected vs actual token for debugging\n"
    " - End-of-input errors propagated from take_token\n"
    " - Pattern matching ensures type safety\n"
    "\n"
    " Why this approach:\n"
    " - Simplest expression parsing for educational clarity\n"
    " - Foundation for more complex numeric expressions\n"
    " - Demonstrates token-to-AST conversion pattern\n"
    " - Sufficient for return statement constant values\n"
    "\n"
    " Future extensions:\n"
    " - Floating-point constants\n"
    " - Character and string literals\n"
    " - Boolean constants (true/false)\n"
    " - Hexadecimal and binary integer formats\n"
    " - Negative number handling with unary minus\n"
).
-spec parse_integer(token_stream()) -> {ok, {ast:expression(), token_stream()}} |
    {error, parse_error()}.
parse_integer(Stream) ->
    case take_token(Stream) of
        {ok, {{constant, I}, New_stream}} ->
            {ok, {{constant, I}, New_stream}};

        {ok, {Other, _}} ->
            {error,
                {parse_error,
                    <<"Expected a constant but found "/utf8,
                        (gleam@string:inspect(Other))/binary>>}};

        {error, E} ->
            {error, E}
    end.

-file("src/parser.gleam", 444).
?DOC(
    " Parse identifier token - variable and function names\n"
    "\n"
    " Identifier parsing strategy:\n"
    " - Consume single Identifier token from token stream\n"
    " - Extract string name from token and return as result\n"
    " - Validate token type with descriptive error reporting\n"
    " - Used for function names, variable names, type names\n"
    "\n"
    " Token-to-string mapping:\n"
    " - tokens.Identifier(name) → name (String)\n"
    " - Preserves exact identifier text from source code\n"
    " - No transformation or validation of identifier contents\n"
    " - Maintains case sensitivity and character sequence\n"
    "\n"
    " Identifier usage contexts:\n"
    " - Function names in function definitions\n"
    " - Variable names in declarations and references\n"
    " - Type names in declarations and annotations\n"
    " - Label names for control flow (future extension)\n"
    "\n"
    " Error handling:\n"
    " - Wrong token type generates clear error message\n"
    " - Shows expected identifier vs actual token found\n"
    " - End-of-input errors propagated from underlying token consumption\n"
    " - Type-safe pattern matching prevents runtime errors\n"
    "\n"
    " Why separate identifier parsing:\n"
    " - Reusable across different syntactic contexts\n"
    " - Centralizes identifier token handling logic\n"
    " - Enables consistent error messages for identifier expectations\n"
    " - Foundation for identifier validation and scoping\n"
    "\n"
    " Future identifier features:\n"
    " - Scope resolution and name binding\n"
    " - Reserved word checking and validation\n"
    " - Unicode identifier support\n"
    " - Namespace and module qualification\n"
    " - Identifier length and character validation\n"
).
-spec parse_identifier(token_stream()) -> {ok, {binary(), token_stream()}} |
    {error, parse_error()}.
parse_identifier(Stream) ->
    case take_token(Stream) of
        {ok, {{identifier, Name}, New_stream}} ->
            {ok, {Name, New_stream}};

        {ok, {Other, _}} ->
            {error,
                {parse_error,
                    <<"Expected an identifier but found "/utf8,
                        (gleam@string:inspect(Other))/binary>>}};

        {error, E} ->
            {error, E}
    end.

-file("src/parser.gleam", 495).
?DOC(
    " Consume specific expected token from stream with validation\n"
    "\n"
    " Token expectation strategy:\n"
    " - Consume next token and verify it matches expected value\n"
    " - Generate descriptive error message for mismatched tokens\n"
    " - Used for parsing fixed syntax elements (keywords, punctuation)\n"
    " - Central validation point for all expected token parsing\n"
    "\n"
    " Validation process:\n"
    " 1. Take next token from stream\n"
    " 2. Compare actual token with expected token using equality\n"
    " 3. Return success if tokens match exactly\n"
    " 4. Generate detailed error message if tokens don't match\n"
    " 5. Propagate underlying token consumption errors\n"
    "\n"
    " Error message format:\n"
    " - \"Expected [expected_token] but found [actual_token]\"\n"
    " - Uses string.inspect for readable token representation\n"
    " - Helps developers identify exact syntax errors\n"
    " - Provides context for debugging parser and source code\n"
    "\n"
    " Why explicit token expectation:\n"
    " - Centralizes token validation logic for consistency\n"
    " - Generates uniform error messages across parser\n"
    " - Makes grammar expectations explicit in parser code\n"
    " - Enables easy modification of error reporting format\n"
    "\n"
    " Usage patterns:\n"
    " - Parsing keywords: expect_token(stream, tokens.KWReturn)\n"
    " - Parsing punctuation: expect_token(stream, tokens.Semicolon)\n"
    " - Parsing operators: expect_token(stream, tokens.Plus) (future)\n"
    " - Any fixed syntax element that must appear at specific points\n"
    "\n"
    " Token equality:\n"
    " - Relies on Gleam's structural equality for token comparison\n"
    " - Works correctly for all token variants and values\n"
    " - Keywords and punctuation have no associated data\n"
    " - Enables precise matching of expected syntax elements\n"
).
-spec expect_token(token_stream(), tokens:token()) -> {ok,
        {tokens:token(), token_stream()}} |
    {error, parse_error()}.
expect_token(Stream, Expected) ->
    case take_token(Stream) of
        {ok, {Actual, New_stream}} ->
            case Actual =:= Expected of
                true ->
                    {ok, {Actual, New_stream}};

                false ->
                    {error,
                        {parse_error,
                            <<<<<<"Expected "/utf8,
                                        (gleam@string:inspect(Expected))/binary>>/binary,
                                    " but found "/utf8>>/binary,
                                (gleam@string:inspect(Actual))/binary>>}}
            end;

        {error, E} ->
            {error, E}
    end.

-file("src/parser.gleam", 292).
-spec parse_prefix(token_stream()) -> {ok, {ast:expression(), token_stream()}} |
    {error, parse_error()}.
parse_prefix(Stream) ->
    case erlang:element(2, Stream) of
        [minus | _] ->
            gleam@result:'try'(
                take_token(Stream),
                fun(_use0) ->
                    {_, S2} = _use0,
                    gleam@result:'try'(
                        parse_prefix(S2),
                        fun(_use0@1) ->
                            {Expr, S3} = _use0@1,
                            case Expr of
                                {constant, I} ->
                                    {ok, {{unary, negate, {constant, I}}, S3}};

                                _ ->
                                    {ok, {{unary, negate, Expr}, S3}}
                            end
                        end
                    )
                end
            );

        [tilde | _] ->
            gleam@result:'try'(
                take_token(Stream),
                fun(_use0@2) ->
                    {_, S2@1} = _use0@2,
                    gleam@result:'try'(
                        parse_prefix(S2@1),
                        fun(_use0@3) ->
                            {Expr@1, S3@1} = _use0@3,
                            case Expr@1 of
                                {constant, I@1} ->
                                    {ok,
                                        {{unary, complement, {constant, I@1}},
                                            S3@1}};

                                _ ->
                                    {ok, {{unary, complement, Expr@1}, S3@1}}
                            end
                        end
                    )
                end
            );

        [open_paren | _] ->
            gleam@result:'try'(
                take_token(Stream),
                fun(_use0@4) ->
                    {_, S2@2} = _use0@4,
                    gleam@result:'try'(
                        parse_expression_bp(S2@2, 0),
                        fun(_use0@5) ->
                            {Expr@2, S3@2} = _use0@5,
                            gleam@result:'try'(
                                expect_token(S3@2, close_paren),
                                fun(_use0@6) ->
                                    {_, S4} = _use0@6,
                                    {ok, {Expr@2, S4}}
                                end
                            )
                        end
                    )
                end
            );

        _ ->
            parse_integer(Stream)
    end.

-file("src/parser.gleam", 282).
-spec parse_expression_bp(token_stream(), integer()) -> {ok,
        {ast:expression(), token_stream()}} |
    {error, parse_error()}.
parse_expression_bp(Stream, Min_bp) ->
    gleam@result:'try'(
        parse_prefix(Stream),
        fun(_use0) ->
            {Left, S} = _use0,
            parse_expression_bp_loop(Left, S, Min_bp)
        end
    ).

-file("src/parser.gleam", 270).
?DOC(
    " Parse expression - value-producing language constructs\n"
    "\n"
    " Expression grammar strategy:\n"
    " - Currently delegates to integer constant parsing\n"
    " - Foundation for operator precedence and associativity\n"
    " - Future: arithmetic operators, function calls, variables\n"
    "\n"
    " Expression hierarchy (future extensions):\n"
    " - Primary expressions: constants, identifiers, parenthesized expressions\n"
    " - Unary expressions: negation, logical not, address-of\n"
    " - Binary expressions: arithmetic, comparison, logical operators\n"
    " - Assignment expressions: variable modification\n"
    " - Function call expressions: function invocation with arguments\n"
    "\n"
    " Why start with constants only:\n"
    " - Simplest expression type for complete compilation pipeline\n"
    " - No operator precedence parsing complexity\n"
    " - Foundation for more sophisticated expression parsing\n"
    " - Sufficient for return statement values\n"
    "\n"
    " Future parsing approach:\n"
    " - Recursive descent with precedence climbing\n"
    " - Separate parsing functions for each precedence level\n"
    " - Left-to-right associativity for same-precedence operators\n"
    " - Proper handling of parentheses for grouping\n"
    "\n"
    " Expression evaluation:\n"
    " - Expressions produce values during code generation\n"
    " - Type checking ensures expression consistency\n"
    " - Constant folding optimizes compile-time known values\n"
    " - Complex expressions generate instruction sequences\n"
).
-spec parse_expression(token_stream()) -> {ok,
        {ast:expression(), token_stream()}} |
    {error, parse_error()}.
parse_expression(Stream) ->
    parse_expression_bp(Stream, 0).

-file("src/parser.gleam", 229).
?DOC(
    " Parse statement - action-performing language constructs\n"
    "\n"
    " Statement grammar rule:\n"
    " - statement ::= \"return\" expression \";\"\n"
    " - Currently: only return statements supported\n"
    " - Future: assignments, conditionals, loops, blocks\n"
    "\n"
    " Return statement parsing:\n"
    " 1. Expect \"return\" keyword\n"
    " 2. Parse expression for return value\n"
    " 3. Expect \";\" statement terminator\n"
    " 4. Construct Return AST node with expression\n"
    "\n"
    " Why return-only statements:\n"
    " - Minimal statement set for complete function compilation\n"
    " - Sufficient for expression-based computational functions\n"
    " - Foundation for more complex statement types\n"
    " - Demonstrates statement vs expression parsing distinction\n"
    "\n"
    " Statement semantics:\n"
    " - Statements perform actions rather than compute values\n"
    " - Return statements terminate function execution\n"
    " - Semicolon termination follows C syntax conventions\n"
    " - Expression evaluation provides return value\n"
    "\n"
    " Error handling:\n"
    " - Missing return keyword generates clear error message\n"
    " - Expression parsing errors propagated with context\n"
    " - Missing semicolon reported as syntax error\n"
    " - Use syntax ensures clean error propagation\n"
    "\n"
    " Future statement extensions:\n"
    " - Variable declarations and assignments\n"
    " - Conditional statements (if-else)\n"
    " - Loop statements (while, for)\n"
    " - Compound statements (blocks with multiple statements)\n"
    " - Control flow statements (break, continue)\n"
).
-spec parse_statement(token_stream()) -> {ok, {ast:statement(), token_stream()}} |
    {error, parse_error()}.
parse_statement(Stream) ->
    gleam@result:'try'(
        expect_token(Stream, k_w_return),
        fun(_use0) ->
            {_, Stream@1} = _use0,
            gleam@result:'try'(
                parse_expression(Stream@1),
                fun(_use0@1) ->
                    {Exp, Stream@2} = _use0@1,
                    gleam@result:'try'(
                        expect_token(Stream@2, semicolon),
                        fun(_use0@2) ->
                            {_, Stream@3} = _use0@2,
                            {ok, {{return, Exp}, Stream@3}}
                        end
                    )
                end
            )
        end
    ).

-file("src/parser.gleam", 177).
?DOC(
    " Parse function definition - complete function declaration and body\n"
    "\n"
    " Function grammar rule:\n"
    " - function_definition ::= \"int\" identifier \"(\" \"void\" \")\" \"{\" statement \"}\"\n"
    " - Fixed function signature: int name(void) { ... }\n"
    " - Single statement body for simplicity\n"
    "\n"
    " Parsing sequence:\n"
    " 1. Expect \"int\" keyword (return type)\n"
    " 2. Parse function identifier (function name)\n"
    " 3. Expect \"(\" (parameter list start)\n"
    " 4. Expect \"void\" (no parameters)\n"
    " 5. Expect \")\" (parameter list end)\n"
    " 6. Expect \"{\" (function body start)\n"
    " 7. Parse single statement (function body)\n"
    " 8. Expect \"}\" (function body end)\n"
    "\n"
    " Why this grammar:\n"
    " - Matches minimal C function syntax for educational clarity\n"
    " - Fixed signature eliminates parameter parsing complexity\n"
    " - Single statement body focuses on core parsing concepts\n"
    " - Foundation for more complex function features\n"
    "\n"
    " Error handling:\n"
    " - Each step can fail with specific error messages\n"
    " - Use syntax for clean error propagation through parsing steps\n"
    " - Descriptive errors help identify exactly where parsing failed\n"
    " - Failed parsing preserves original stream state\n"
    "\n"
    " Future extensions:\n"
    " - Multiple parameter types and names\n"
    " - Complex statement blocks with local variables\n"
    " - Function attributes and modifiers\n"
    " - Generic and template functions\n"
).
-spec parse_function_definition(token_stream()) -> {ok,
        {ast:function_definition(), token_stream()}} |
    {error, parse_error()}.
parse_function_definition(Stream) ->
    gleam@result:'try'(
        expect_token(Stream, k_w_int),
        fun(_use0) ->
            {_, Stream@1} = _use0,
            gleam@result:'try'(
                parse_identifier(Stream@1),
                fun(_use0@1) ->
                    {Name, Stream@2} = _use0@1,
                    gleam@result:'try'(
                        expect_token(Stream@2, open_paren),
                        fun(_use0@2) ->
                            {_, Stream@3} = _use0@2,
                            gleam@result:'try'(
                                expect_token(Stream@3, k_w_void),
                                fun(_use0@3) ->
                                    {_, Stream@4} = _use0@3,
                                    gleam@result:'try'(
                                        expect_token(Stream@4, close_paren),
                                        fun(_use0@4) ->
                                            {_, Stream@5} = _use0@4,
                                            gleam@result:'try'(
                                                expect_token(
                                                    Stream@5,
                                                    open_brace
                                                ),
                                                fun(_use0@5) ->
                                                    {_, Stream@6} = _use0@5,
                                                    gleam@result:'try'(
                                                        parse_statement(
                                                            Stream@6
                                                        ),
                                                        fun(_use0@6) ->
                                                            {Statement,
                                                                Stream@7} = _use0@6,
                                                            gleam@result:'try'(
                                                                expect_token(
                                                                    Stream@7,
                                                                    close_brace
                                                                ),
                                                                fun(_use0@7) ->
                                                                    {_,
                                                                        Stream@8} = _use0@7,
                                                                    {ok,
                                                                        {{function,
                                                                                Name,
                                                                                Statement},
                                                                            Stream@8}}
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

-file("src/parser.gleam", 131).
?DOC(
    " Parse complete program structure - top-level grammar rule\n"
    "\n"
    " Program grammar rule:\n"
    " - program ::= function_definition\n"
    " - Currently: single function programs only\n"
    " - Future: multiple functions, global declarations\n"
    "\n"
    " Parsing strategy:\n"
    " - Parse single function definition as complete program\n"
    " - Verify no extra tokens remain after function (syntax error if any)\n"
    " - Construct Program AST node containing the function\n"
    " - Ensure complete token consumption for clean parsing\n"
    "\n"
    " Error handling:\n"
    " - Propagate function definition parsing errors upward\n"
    " - Report unexpected tokens after complete function\n"
    " - Provide clear error messages for incomplete or malformed programs\n"
    "\n"
    " Why single function validation:\n"
    " - Current language subset supports only one function per file\n"
    " - Extra tokens indicate syntax errors or unsupported features\n"
    " - Complete token consumption ensures parser handled entire input\n"
    " - Foundation for multi-function programs in future versions\n"
    "\n"
    " Grammar enforcement:\n"
    " - Strictly follows grammar production rules\n"
    " - Rejects programs that don't match expected structure\n"
    " - Enables clear error messages for syntax violations\n"
    " - Provides foundation for language feature extensions\n"
).
-spec parse_program(token_stream()) -> {ok, ast:program()} |
    {error, parse_error()}.
parse_program(Stream) ->
    case parse_function_definition(Stream) of
        {ok, {Func_def, Remaining_stream}} ->
            case erlang:element(2, Remaining_stream) of
                [] ->
                    {ok, {program, Func_def}};

                _ ->
                    {error,
                        {parse_error,
                            <<"Unexpected tokens after function definition"/utf8>>}}
            end;

        {error, E} ->
            {error, E}
    end.

-file("src/parser.gleam", 97).
?DOC(
    " Main parser entry point - converts token sequence to Abstract Syntax Tree\n"
    "\n"
    " Parser design strategy:\n"
    " - Top-down recursive descent parser for predictable control flow\n"
    " - Single-pass parsing without backtracking for efficiency\n"
    " - Functional approach with immutable data structures\n"
    " - Clear error propagation through Result types\n"
    "\n"
    " Parsing pipeline:\n"
    " 1. Initialize token stream with position tracking\n"
    " 2. Parse complete program structure starting from top-level grammar\n"
    " 3. Propagate any parsing errors with context to caller\n"
    " 4. Return complete AST for successful parsing\n"
    "\n"
    " Why this design:\n"
    " - Simple and predictable parsing algorithm\n"
    " - Easy to understand and debug parser behavior\n"
    " - Clear separation between tokenization and parsing phases\n"
    " - Functional approach enables easy testing and composition\n"
    " - Result type makes parsing failures explicit and handleable\n"
    "\n"
    " Grammar structure:\n"
    " - Program is top-level non-terminal in grammar\n"
    " - Parser follows grammar production rules precisely\n"
    " - Each grammar rule implemented as separate parsing function\n"
    " - Recursive descent naturally handles nested language constructs\n"
).
-spec parse(list(tokens:token())) -> {ok, ast:program()} |
    {error, parse_error()}.
parse(Tokens) ->
    Stream = {token_stream, Tokens, 0},
    parse_program(Stream).

-file("src/parser.gleam", 323).
-spec parse_expression_bp_loop(ast:expression(), token_stream(), integer()) -> {ok,
        {ast:expression(), token_stream()}} |
    {error, parse_error()}.
parse_expression_bp_loop(Left, S, Min_bp) ->
    case erlang:element(2, S) of
        [] ->
            {ok, {Left, S}};

        [Tok | _] ->
            case operator_bp(Tok) of
                {ok, {Op, L_bp, R_bp}} ->
                    case L_bp < Min_bp of
                        true ->
                            {ok, {Left, S}};

                        false ->
                            gleam@result:'try'(
                                take_token(S),
                                fun(_use0) ->
                                    {_, S2} = _use0,
                                    gleam@result:'try'(
                                        parse_expression_bp(S2, R_bp),
                                        fun(_use0@1) ->
                                            {Right, S3} = _use0@1,
                                            New_left = {binary, Op, Left, Right},
                                            parse_expression_bp_loop(
                                                New_left,
                                                S3,
                                                Min_bp
                                            )
                                        end
                                    )
                                end
                            )
                    end;

                {error, _} ->
                    {ok, {Left, S}}
            end
    end.
