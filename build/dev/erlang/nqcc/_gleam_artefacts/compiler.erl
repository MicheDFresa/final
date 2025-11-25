-module(compiler).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/compiler.gleam").
-export([compile/3]).
-export_type([compile_error/0]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-type compile_error() :: {lex_error, lexer:lex_error()} |
    {parse_error, parser:parse_error()} |
    {emit_error, binary()} |
    {i_o_error, binary()}.

-file("src/compiler.gleam", 141).
?DOC(
    " Print tokens to console for debugging purposes\n"
    "\n"
    " Lexical analysis strategy:\n"
    " - Transform raw source text into structured token sequence\n"
    " - Display tokens with line numbers for easy reference\n"
    " - Allows immediate inspection of lexical output without writing files\n"
    " - Useful for interactive debugging and educational purposes\n"
    " - Maintains pipeline consistency by returning Result(Nil, CompileError)\n"
    " Save AST to a file and print confirmation\n"
    "\n"
    " Parsing stage strategy:\n"
    " - Generate Abstract Syntax Tree (AST) from token list\n"
    " - Persist AST to a human-readable file \"ast_output.txt\"\n"
    " - Print a confirmation message in console for user feedback\n"
    " - Enables inspection of program structure for debugging or learning\n"
    " - Keeps compilation pipeline explicit by returning Result(Nil, CompileError)\n"
    " Convert source code to token list (lexical analysis stage)\n"
    "\n"
    " Lexical analysis purpose:\n"
    " - Transform raw source text into structured token sequence\n"
    " - Handle whitespace, comments, and lexical rules\n"
    " - Detect invalid characters and lexical errors early\n"
    " - Prepare structured input for syntax analysis\n"
    "\n"
    " Why separate function:\n"
    " - Reusable across multiple compilation stages\n"
    " - Clear single responsibility (source → tokens)\n"
    " - Enables isolated testing of lexical analysis\n"
    " - Error mapping converts lexer errors to compiler errors\n"
    " - Part of compilation pipeline pattern\n"
).
-spec compile_to_tokens(binary()) -> {ok, list(tokens:token())} |
    {error, compile_error()}.
compile_to_tokens(Source) ->
    gleam@result:map_error(
        lexer:lex(Source),
        fun(Field@0) -> {lex_error, Field@0} end
    ).

-file("src/compiler.gleam", 159).
?DOC(
    " Convert source code to Abstract Syntax Tree (syntax analysis stage)\n"
    "\n"
    " Syntax analysis pipeline:\n"
    " - First perform lexical analysis to get tokens\n"
    " - Then perform syntax analysis to build AST structure\n"
    " - Check for syntax errors and malformed constructs\n"
    " - Produce structured representation of program semantics\n"
    "\n"
    " Why this approach:\n"
    " - Builds on lexical analysis (don't repeat tokenization)\n"
    " - Two-stage parsing follows standard compiler design\n"
    " - AST representation enables semantic analysis and optimization\n"
    " - Error handling preserves context from both lex and parse stages\n"
    " - Pipeline composition makes data flow explicit\n"
).
-spec compile_to_ast(binary()) -> {ok, ast:program()} | {error, compile_error()}.
compile_to_ast(Source) ->
    gleam@result:'try'(
        compile_to_tokens(Source),
        fun(Tokens) ->
            gleam@result:map_error(
                parser:parse(Tokens),
                fun(Field@0) -> {parse_error, Field@0} end
            )
        end
    ).

-file("src/compiler.gleam", 178).
?DOC(
    " Convert source code to assembly representation (code generation stage)\n"
    "\n"
    " Code generation pipeline:\n"
    " - Perform lexical and syntax analysis to get AST\n"
    " - Transform AST into target assembly instructions\n"
    " - Handle platform-independent code generation\n"
    " - Produce assembly that can be emitted to files\n"
    "\n"
    " Why codegen doesn't return Result:\n"
    " - Code generation from valid AST should always succeed\n"
    " - AST structure guarantees we have valid program semantics\n"
    " - No external dependencies or I/O in pure code generation\n"
    " - Simplifies error handling - parser catches semantic errors\n"
    " - If codegen fails, it indicates a compiler bug, not user error\n"
).
-spec compile_to_asm(binary()) -> {ok, assembly:assembly()} |
    {error, compile_error()}.
compile_to_asm(Source) ->
    gleam@result:'try'(
        compile_to_ast(Source),
        fun(Ast) ->
            Tacky_prog = tacky:lower_program(Ast),
            {ok, tacky:to_assembly(Tacky_prog, case Ast of
                        {program, {function, Name, _}} ->
                            Name
                    end)}
        end
    ).

-file("src/compiler.gleam", 196).
?DOC(
    " Format a token for user-friendly display\n"
    "\n"
    " Token formatting strategy:\n"
    " - Show token type clearly with descriptive names\n"
    " - Include associated data for tokens that carry information\n"
    " - Use consistent formatting for readability\n"
    " - Make output suitable for debugging and educational purposes\n"
).
-spec format_token(tokens:token()) -> binary().
format_token(Token) ->
    case Token of
        {identifier, Name} ->
            <<<<"IDENTIFIER(\""/utf8, Name/binary>>/binary, "\")"/utf8>>;

        {constant, Value} ->
            <<<<"CONSTANT("/utf8, (erlang:integer_to_binary(Value))/binary>>/binary,
                ")"/utf8>>;

        k_w_int ->
            <<"KEYWORD_INT"/utf8>>;

        k_w_return ->
            <<"KEYWORD_RETURN"/utf8>>;

        k_w_void ->
            <<"KEYWORD_VOID"/utf8>>;

        open_paren ->
            <<"OPEN_PAREN"/utf8>>;

        close_paren ->
            <<"CLOSE_PAREN"/utf8>>;

        open_brace ->
            <<"OPEN_BRACE"/utf8>>;

        close_brace ->
            <<"CLOSE_BRACE"/utf8>>;

        semicolon ->
            <<"SEMICOLON"/utf8>>;

        minus ->
            <<"MINUS"/utf8>>;

        tilde ->
            <<"TILDE"/utf8>>;

        plus ->
            <<"PLUS"/utf8>>;

        star ->
            <<"STAR"/utf8>>;

        slash ->
            <<"SLASH"/utf8>>;

        percent ->
            <<"PERCENT"/utf8>>;

        comment ->
            <<"COMMENT"/utf8>>
    end.

-file("src/compiler.gleam", 233).
?DOC(
    " Read source file content with proper error handling\n"
    "\n"
    " File reading strategy:\n"
    " - Use simplifile for cross-platform file operations\n"
    " - Convert file system errors to compilation errors\n"
    " - Return file content as string for lexical analysis\n"
    " - Provide descriptive error messages with filename context\n"
    "\n"
    " Why separate function:\n"
    " - Centralizes file I/O error handling logic\n"
    " - Converts external library errors to our error types\n"
    " - Makes file reading explicit in compilation pipeline\n"
    " - Enables easy testing with mock file systems\n"
    " - Follows single responsibility principle\n"
    " - Used once at start of compilation, before pure transformations\n"
).
-spec read_file(binary()) -> {ok, binary()} | {error, compile_error()}.
read_file(Filename) ->
    case simplifile:read(Filename) of
        {ok, Content} ->
            {ok, Content};

        {error, _} ->
            {error,
                {i_o_error, <<"Could not read file: "/utf8, Filename/binary>>}}
    end.

-file("src/compiler.gleam", 66).
?DOC(
    " Main compilation entry point with stage-based compilation control\n"
    "\n"
    " Compilation pipeline strategy:\n"
    " - Each stage builds upon the previous stages' output\n"
    " - Early exit when reaching the requested compilation stage\n"
    " - Pipeline functions eliminate code duplication across stages\n"
    " - File reading happens once, then data flows through stages\n"
    "\n"
    " Stage progression logic:\n"
    " - Lex: source → tokens printed to console (stop)\n"
    "   - Lexical analysis is performed and tokens are immediately displayed\n"
    "     for debugging or educational purposes\n"
    " - Parse: source → AST saved to file and printed (stop)\n"
    "   - Parsing generates the AST, saves it to \"ast_output.txt\", and prints\n"
    "     confirmation for user inspection\n"
    " - Codegen: source → AST → assembly (stop)\n"
    " - Assembly: source → tokens → AST → assembly → .s file (stop)\n"
    " - Object: source → tokens → AST → assembly → .s file → .o file (stop)\n"
    " - Executable: source → tokens → AST → assembly → .s file → executable\n"
    "\n"
    " Why this design:\n"
    " - Matches standard compiler architecture (gcc -E, -S, -c, -o flags)\n"
    " - Each stage can be tested and debugged independently\n"
    " - Pipeline pattern eliminates duplicate computation\n"
    " - Clear separation of concerns between compilation stages\n"
    " - Easy to add new intermediate representations or stages\n"
    " - Follows functional programming composition principles\n"
).
-spec compile(settings:stage(), binary(), settings:platform()) -> {ok, nil} |
    {error, compile_error()}.
compile(Stage, Src_file, Platform) ->
    gleam@result:'try'(read_file(Src_file), fun(Source) -> case Stage of
                lex ->
                    gleam@result:'try'(
                        compile_to_tokens(Source),
                        fun(Tokens) ->
                            gleam_stdlib:println(<<"Tokens:"/utf8>>),
                            _pipe = gleam@list:index_map(
                                Tokens,
                                fun(Token, Index) ->
                                    gleam_stdlib:println(
                                        <<<<(gleam@string:pad_start(
                                                    erlang:integer_to_binary(
                                                        Index + 1
                                                    ),
                                                    3,
                                                    <<" "/utf8>>
                                                ))/binary,
                                                ": "/utf8>>/binary,
                                            (format_token(Token))/binary>>
                                    )
                                end
                            ),
                            gleam@list:each(_pipe, fun(_) -> nil end),
                            {ok, nil}
                        end
                    );

                parse ->
                    gleam@result:'try'(
                        compile_to_ast(Source),
                        fun(Ast) ->
                            Filename = <<"ast_output.txt"/utf8>>,
                            ast_printer:write_program_to_file(Ast, Filename),
                            gleam_stdlib:println(
                                <<"AST written to "/utf8, Filename/binary>>
                            ),
                            {ok, nil}
                        end
                    );

                codegen ->
                    gleam@result:'try'(
                        compile_to_asm(Source),
                        fun(_) -> {ok, nil} end
                    );

                assembly ->
                    gleam@result:'try'(
                        compile_to_asm(Source),
                        fun(Asm) ->
                            Asm_filename = <<(gleam@string:drop_end(Src_file, 2))/binary,
                                ".s"/utf8>>,
                            gleam@result:map_error(
                                emitter:emit(Asm_filename, Asm, Platform),
                                fun(Field@0) -> {emit_error, Field@0} end
                            )
                        end
                    );

                object ->
                    gleam@result:'try'(
                        compile_to_asm(Source),
                        fun(Asm) ->
                            Asm_filename = <<(gleam@string:drop_end(Src_file, 2))/binary,
                                ".s"/utf8>>,
                            gleam@result:map_error(
                                emitter:emit(Asm_filename, Asm, Platform),
                                fun(Field@0) -> {emit_error, Field@0} end
                            )
                        end
                    );

                executable ->
                    gleam@result:'try'(
                        compile_to_asm(Source),
                        fun(Asm) ->
                            Asm_filename = <<(gleam@string:drop_end(Src_file, 2))/binary,
                                ".s"/utf8>>,
                            gleam@result:map_error(
                                emitter:emit(Asm_filename, Asm, Platform),
                                fun(Field@0) -> {emit_error, Field@0} end
                            )
                        end
                    )
            end end).
