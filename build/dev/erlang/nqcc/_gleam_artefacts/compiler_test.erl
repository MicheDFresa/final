-module(compiler_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test\\compiler_test.gleam").
-export([compile_lex_stage_valid_source_test/0, compile_parse_stage_valid_source_test/0, compile_codegen_stage_valid_source_test/0, compile_assembly_stage_valid_source_test/0, compile_executable_stage_valid_source_test/0, compile_macos_platform_test/0, compile_file_not_found_error_test/0, compile_lex_error_invalid_character_test/0, compile_parse_error_invalid_syntax_test/0, compile_parse_error_missing_semicolon_test/0, compile_empty_file_test/0, compile_whitespace_only_test/0, compile_different_function_names_test/0, compile_multiple_stages_same_file_test/0]).

-file("test\\compiler_test.gleam", 7).
-spec compile_lex_stage_valid_source_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_lex_stage_valid_source_test() ->
    Test_file = <<"test_lex.c"/utf8>>,
    Source = <<"int main(void) { return 42; }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(lex, Test_file, linux),
    gleeunit@should:be_ok(_pipe),
    _ = simplifile_erl:delete(Test_file).

-file("test\\compiler_test.gleam", 21).
-spec compile_parse_stage_valid_source_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_parse_stage_valid_source_test() ->
    Test_file = <<"test_parse.c"/utf8>>,
    Source = <<"int main(void) { return 0; }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(parse, Test_file, linux),
    gleeunit@should:be_ok(_pipe),
    _ = simplifile_erl:delete(Test_file).

-file("test\\compiler_test.gleam", 35).
-spec compile_codegen_stage_valid_source_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_codegen_stage_valid_source_test() ->
    Test_file = <<"test_codegen.c"/utf8>>,
    Source = <<"int foo(void) { return 123; }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(codegen, Test_file, linux),
    gleeunit@should:be_ok(_pipe),
    _ = simplifile_erl:delete(Test_file).

-file("test\\compiler_test.gleam", 49).
-spec compile_assembly_stage_valid_source_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_assembly_stage_valid_source_test() ->
    Test_file = <<"test_assembly.c"/utf8>>,
    Source = <<"int main(void) { return 42; }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(assembly, Test_file, linux),
    gleeunit@should:be_ok(_pipe),
    Asm_file = <<"test_assembly.s"/utf8>>,
    _pipe@1 = simplifile:read(Asm_file),
    gleeunit@should:be_ok(_pipe@1),
    _ = simplifile_erl:delete(Test_file),
    _ = simplifile_erl:delete(Asm_file).

-file("test\\compiler_test.gleam", 69).
-spec compile_executable_stage_valid_source_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_executable_stage_valid_source_test() ->
    Test_file = <<"test_executable.c"/utf8>>,
    Source = <<"int main(void) { return 0; }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(executable, Test_file, linux),
    gleeunit@should:be_ok(_pipe),
    Asm_file = <<"test_executable.s"/utf8>>,
    _pipe@1 = simplifile:read(Asm_file),
    gleeunit@should:be_ok(_pipe@1),
    _ = simplifile_erl:delete(Test_file),
    _ = simplifile_erl:delete(Asm_file).

-file("test\\compiler_test.gleam", 89).
-spec compile_macos_platform_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_macos_platform_test() ->
    Test_file = <<"test_macos.c"/utf8>>,
    Source = <<"int main(void) { return 1; }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(assembly, Test_file, o_s_x),
    gleeunit@should:be_ok(_pipe),
    Asm_file = <<"test_macos.s"/utf8>>,
    _pipe@1 = simplifile:read(Asm_file),
    gleeunit@should:be_ok(_pipe@1),
    _ = simplifile_erl:delete(Test_file),
    _ = simplifile_erl:delete(Asm_file).

-file("test\\compiler_test.gleam", 109).
-spec compile_file_not_found_error_test() -> compiler:compile_error().
compile_file_not_found_error_test() ->
    Nonexistent_file = <<"does_not_exist.c"/utf8>>,
    _pipe = compiler:compile(lex, Nonexistent_file, linux),
    gleeunit@should:be_error(_pipe).

-file("test\\compiler_test.gleam", 116).
-spec compile_lex_error_invalid_character_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_lex_error_invalid_character_test() ->
    Test_file = <<"test_lex_error.c"/utf8>>,
    Source = <<"int main(void) { return @; }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(lex, Test_file, linux),
    gleeunit@should:be_error(_pipe),
    _ = simplifile_erl:delete(Test_file).

-file("test\\compiler_test.gleam", 130).
-spec compile_parse_error_invalid_syntax_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_parse_error_invalid_syntax_test() ->
    Test_file = <<"test_parse_error.c"/utf8>>,
    Source = <<"int main(void { return 42; }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(parse, Test_file, linux),
    gleeunit@should:be_error(_pipe),
    _ = simplifile_erl:delete(Test_file).

-file("test\\compiler_test.gleam", 144).
-spec compile_parse_error_missing_semicolon_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_parse_error_missing_semicolon_test() ->
    Test_file = <<"test_parse_error2.c"/utf8>>,
    Source = <<"int main(void) { return 42 }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(parse, Test_file, linux),
    gleeunit@should:be_error(_pipe),
    _ = simplifile_erl:delete(Test_file).

-file("test\\compiler_test.gleam", 158).
-spec compile_empty_file_test() -> {ok, nil} | {error, simplifile:file_error()}.
compile_empty_file_test() ->
    Test_file = <<"test_empty.c"/utf8>>,
    Source = <<""/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(lex, Test_file, linux),
    gleeunit@should:be_ok(_pipe),
    _ = simplifile_erl:delete(Test_file).

-file("test\\compiler_test.gleam", 172).
-spec compile_whitespace_only_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_whitespace_only_test() ->
    Test_file = <<"test_whitespace.c"/utf8>>,
    Source = <<"   \n\t   \n  "/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(lex, Test_file, linux),
    gleeunit@should:be_ok(_pipe),
    _ = simplifile_erl:delete(Test_file).

-file("test\\compiler_test.gleam", 186).
-spec compile_different_function_names_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_different_function_names_test() ->
    Test_file = <<"test_different_names.c"/utf8>>,
    Source = <<"int my_custom_function(void) { return 999; }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(assembly, Test_file, linux),
    gleeunit@should:be_ok(_pipe),
    Asm_file = <<"test_different_names.s"/utf8>>,
    case simplifile:read(Asm_file) of
        {ok, Content} ->
            _pipe@1 = gleam_stdlib:contains_string(
                Content,
                <<"my_custom_function"/utf8>>
            ),
            gleeunit@should:be_true(_pipe@1);

        {error, _} ->
            gleeunit@should:be_true(false)
    end,
    _ = simplifile_erl:delete(Test_file),
    _ = simplifile_erl:delete(Asm_file).

-file("test\\compiler_test.gleam", 211).
-spec compile_multiple_stages_same_file_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_multiple_stages_same_file_test() ->
    Test_file = <<"test_multiple.c"/utf8>>,
    Source = <<"int test(void) { return 5; }"/utf8>>,
    _ = simplifile:write(Test_file, Source),
    _pipe = compiler:compile(lex, Test_file, linux),
    gleeunit@should:be_ok(_pipe),
    _pipe@1 = compiler:compile(parse, Test_file, linux),
    gleeunit@should:be_ok(_pipe@1),
    _pipe@2 = compiler:compile(codegen, Test_file, linux),
    gleeunit@should:be_ok(_pipe@2),
    _ = simplifile_erl:delete(Test_file).
