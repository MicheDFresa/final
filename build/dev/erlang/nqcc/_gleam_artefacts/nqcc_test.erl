-module(nqcc_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test\\nqcc_test.gleam").
-export([main/0, lex_empty_input_test/0, lex_simple_return_statement_test/0, lex_function_definition_test/0, lex_with_whitespace_test/0, lex_identifiers_test/0, lex_integer_literals_test/0, lex_keywords_test/0, lex_punctuation_test/0, lex_mixed_tokens_test/0, lex_newlines_and_tabs_test/0, lex_arithmetic_expressions_test/0, lex_void_function_test/0, lex_large_numbers_test/0, lex_error_invalid_character_test/0, lex_error_invalid_token_test/0, parse_empty_token_list_test/0, parse_simple_function_test/0, parse_function_with_zero_return_test/0, parse_function_with_large_number_test/0, parse_function_with_different_name_test/0, parse_error_missing_return_type_test/0, parse_error_missing_function_name_test/0, parse_error_missing_open_paren_test/0, parse_error_missing_close_paren_test/0, parse_error_missing_open_brace_test/0, parse_error_missing_close_brace_test/0, parse_error_missing_return_keyword_test/0, parse_error_missing_semicolon_test/0, parse_error_unexpected_token_test/0, parse_error_premature_end_test/0, parse_error_extra_tokens_test/0, generate_simple_function_test/0, generate_function_with_zero_return_test/0, generate_function_with_different_name_test/0, generate_function_with_large_number_test/0, generate_function_with_negative_number_test/0, generate_preserves_function_name_test/0, generate_creates_correct_instruction_count_test/0, generate_first_instruction_is_mov_test/0, generate_second_instruction_is_ret_test/0, generate_mov_uses_immediate_operand_test/0, generate_mov_targets_register_test/0, emit_simple_assembly_test/0, emit_creates_file_with_content_test/0, emit_different_function_names_test/0, emit_different_immediate_values_test/0, emit_negative_immediate_values_test/0, emit_macos_platform_test/0, emit_creates_proper_s_extension_test/0, emit_overwrites_existing_file_test/0, compile_lex_stage_valid_source_test/0, compile_parse_stage_valid_source_test/0, compile_codegen_stage_valid_source_test/0, compile_assembly_stage_valid_source_test/0, compile_executable_stage_valid_source_test/0, compile_macos_platform_test/0, compile_file_not_found_error_test/0, compile_lex_error_invalid_character_test/0, compile_parse_error_invalid_syntax_test/0, compile_parse_error_missing_semicolon_test/0, compile_empty_file_test/0, compile_whitespace_only_test/0, compile_different_function_names_test/0, compile_multiple_stages_same_file_test/0]).

-file("test\\nqcc_test.gleam", 10).
-spec main() -> nil.
main() ->
    gleeunit:main().

-file("test\\nqcc_test.gleam", 17).
-spec lex_empty_input_test() -> nil.
lex_empty_input_test() ->
    lexer_test:lex_empty_input_test().

-file("test\\nqcc_test.gleam", 21).
-spec lex_simple_return_statement_test() -> nil.
lex_simple_return_statement_test() ->
    lexer_test:lex_simple_return_statement_test().

-file("test\\nqcc_test.gleam", 25).
-spec lex_function_definition_test() -> nil.
lex_function_definition_test() ->
    lexer_test:lex_function_definition_test().

-file("test\\nqcc_test.gleam", 29).
-spec lex_with_whitespace_test() -> nil.
lex_with_whitespace_test() ->
    lexer_test:lex_with_whitespace_test().

-file("test\\nqcc_test.gleam", 33).
-spec lex_identifiers_test() -> nil.
lex_identifiers_test() ->
    lexer_test:lex_identifiers_test().

-file("test\\nqcc_test.gleam", 37).
-spec lex_integer_literals_test() -> nil.
lex_integer_literals_test() ->
    lexer_test:lex_integer_literals_test().

-file("test\\nqcc_test.gleam", 41).
-spec lex_keywords_test() -> nil.
lex_keywords_test() ->
    lexer_test:lex_keywords_test().

-file("test\\nqcc_test.gleam", 45).
-spec lex_punctuation_test() -> nil.
lex_punctuation_test() ->
    lexer_test:lex_punctuation_test().

-file("test\\nqcc_test.gleam", 49).
-spec lex_mixed_tokens_test() -> nil.
lex_mixed_tokens_test() ->
    lexer_test:lex_mixed_tokens_test().

-file("test\\nqcc_test.gleam", 53).
-spec lex_newlines_and_tabs_test() -> nil.
lex_newlines_and_tabs_test() ->
    lexer_test:lex_newlines_and_tabs_test().

-file("test\\nqcc_test.gleam", 57).
-spec lex_arithmetic_expressions_test() -> nil.
lex_arithmetic_expressions_test() ->
    lexer_test:lex_arithmetic_expressions_test().

-file("test\\nqcc_test.gleam", 61).
-spec lex_void_function_test() -> nil.
lex_void_function_test() ->
    lexer_test:lex_void_function_test().

-file("test\\nqcc_test.gleam", 65).
-spec lex_large_numbers_test() -> nil.
lex_large_numbers_test() ->
    lexer_test:lex_large_numbers_test().

-file("test\\nqcc_test.gleam", 69).
-spec lex_error_invalid_character_test() -> lexer:lex_error().
lex_error_invalid_character_test() ->
    lexer_test:lex_error_invalid_character_test().

-file("test\\nqcc_test.gleam", 73).
-spec lex_error_invalid_token_test() -> lexer:lex_error().
lex_error_invalid_token_test() ->
    lexer_test:lex_error_invalid_token_test().

-file("test\\nqcc_test.gleam", 78).
-spec parse_empty_token_list_test() -> parser:parse_error().
parse_empty_token_list_test() ->
    parser_test:parse_empty_token_list_test().

-file("test\\nqcc_test.gleam", 82).
-spec parse_simple_function_test() -> nil.
parse_simple_function_test() ->
    parser_test:parse_simple_function_test().

-file("test\\nqcc_test.gleam", 86).
-spec parse_function_with_zero_return_test() -> nil.
parse_function_with_zero_return_test() ->
    parser_test:parse_function_with_zero_return_test().

-file("test\\nqcc_test.gleam", 90).
-spec parse_function_with_large_number_test() -> nil.
parse_function_with_large_number_test() ->
    parser_test:parse_function_with_large_number_test().

-file("test\\nqcc_test.gleam", 94).
-spec parse_function_with_different_name_test() -> nil.
parse_function_with_different_name_test() ->
    parser_test:parse_function_with_different_name_test().

-file("test\\nqcc_test.gleam", 98).
-spec parse_error_missing_return_type_test() -> parser:parse_error().
parse_error_missing_return_type_test() ->
    parser_test:parse_error_missing_return_type_test().

-file("test\\nqcc_test.gleam", 102).
-spec parse_error_missing_function_name_test() -> parser:parse_error().
parse_error_missing_function_name_test() ->
    parser_test:parse_error_missing_function_name_test().

-file("test\\nqcc_test.gleam", 106).
-spec parse_error_missing_open_paren_test() -> parser:parse_error().
parse_error_missing_open_paren_test() ->
    parser_test:parse_error_missing_open_paren_test().

-file("test\\nqcc_test.gleam", 110).
-spec parse_error_missing_close_paren_test() -> parser:parse_error().
parse_error_missing_close_paren_test() ->
    parser_test:parse_error_missing_close_paren_test().

-file("test\\nqcc_test.gleam", 114).
-spec parse_error_missing_open_brace_test() -> parser:parse_error().
parse_error_missing_open_brace_test() ->
    parser_test:parse_error_missing_open_brace_test().

-file("test\\nqcc_test.gleam", 118).
-spec parse_error_missing_close_brace_test() -> parser:parse_error().
parse_error_missing_close_brace_test() ->
    parser_test:parse_error_missing_close_brace_test().

-file("test\\nqcc_test.gleam", 122).
-spec parse_error_missing_return_keyword_test() -> parser:parse_error().
parse_error_missing_return_keyword_test() ->
    parser_test:parse_error_missing_return_keyword_test().

-file("test\\nqcc_test.gleam", 126).
-spec parse_error_missing_semicolon_test() -> parser:parse_error().
parse_error_missing_semicolon_test() ->
    parser_test:parse_error_missing_semicolon_test().

-file("test\\nqcc_test.gleam", 130).
-spec parse_error_unexpected_token_test() -> parser:parse_error().
parse_error_unexpected_token_test() ->
    parser_test:parse_error_unexpected_token_test().

-file("test\\nqcc_test.gleam", 134).
-spec parse_error_premature_end_test() -> parser:parse_error().
parse_error_premature_end_test() ->
    parser_test:parse_error_premature_end_test().

-file("test\\nqcc_test.gleam", 138).
-spec parse_error_extra_tokens_test() -> parser:parse_error().
parse_error_extra_tokens_test() ->
    parser_test:parse_error_extra_tokens_test().

-file("test\\nqcc_test.gleam", 143).
-spec generate_simple_function_test() -> nil.
generate_simple_function_test() ->
    codegen_test:generate_simple_function_test().

-file("test\\nqcc_test.gleam", 147).
-spec generate_function_with_zero_return_test() -> nil.
generate_function_with_zero_return_test() ->
    codegen_test:generate_function_with_zero_return_test().

-file("test\\nqcc_test.gleam", 151).
-spec generate_function_with_different_name_test() -> nil.
generate_function_with_different_name_test() ->
    codegen_test:generate_function_with_different_name_test().

-file("test\\nqcc_test.gleam", 155).
-spec generate_function_with_large_number_test() -> nil.
generate_function_with_large_number_test() ->
    codegen_test:generate_function_with_large_number_test().

-file("test\\nqcc_test.gleam", 159).
-spec generate_function_with_negative_number_test() -> nil.
generate_function_with_negative_number_test() ->
    codegen_test:generate_function_with_negative_number_test().

-file("test\\nqcc_test.gleam", 163).
-spec generate_preserves_function_name_test() -> nil.
generate_preserves_function_name_test() ->
    codegen_test:generate_preserves_function_name_test().

-file("test\\nqcc_test.gleam", 167).
-spec generate_creates_correct_instruction_count_test() -> nil.
generate_creates_correct_instruction_count_test() ->
    codegen_test:generate_creates_correct_instruction_count_test().

-file("test\\nqcc_test.gleam", 171).
-spec generate_first_instruction_is_mov_test() -> nil.
generate_first_instruction_is_mov_test() ->
    codegen_test:generate_first_instruction_is_mov_test().

-file("test\\nqcc_test.gleam", 175).
-spec generate_second_instruction_is_ret_test() -> nil.
generate_second_instruction_is_ret_test() ->
    codegen_test:generate_second_instruction_is_ret_test().

-file("test\\nqcc_test.gleam", 179).
-spec generate_mov_uses_immediate_operand_test() -> nil.
generate_mov_uses_immediate_operand_test() ->
    codegen_test:generate_mov_uses_immediate_operand_test().

-file("test\\nqcc_test.gleam", 183).
-spec generate_mov_targets_register_test() -> nil.
generate_mov_targets_register_test() ->
    codegen_test:generate_mov_targets_register_test().

-file("test\\nqcc_test.gleam", 188).
-spec emit_simple_assembly_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_simple_assembly_test() ->
    emitter_test:emit_simple_assembly_test().

-file("test\\nqcc_test.gleam", 192).
-spec emit_creates_file_with_content_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_creates_file_with_content_test() ->
    emitter_test:emit_creates_file_with_content_test().

-file("test\\nqcc_test.gleam", 196).
-spec emit_different_function_names_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_different_function_names_test() ->
    emitter_test:emit_different_function_names_test().

-file("test\\nqcc_test.gleam", 200).
-spec emit_different_immediate_values_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_different_immediate_values_test() ->
    emitter_test:emit_different_immediate_values_test().

-file("test\\nqcc_test.gleam", 204).
-spec emit_negative_immediate_values_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_negative_immediate_values_test() ->
    emitter_test:emit_negative_immediate_values_test().

-file("test\\nqcc_test.gleam", 208).
-spec emit_macos_platform_test() -> {ok, nil} | {error, simplifile:file_error()}.
emit_macos_platform_test() ->
    emitter_test:emit_macos_platform_test().

-file("test\\nqcc_test.gleam", 212).
-spec emit_creates_proper_s_extension_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_creates_proper_s_extension_test() ->
    emitter_test:emit_creates_proper_s_extension_test().

-file("test\\nqcc_test.gleam", 216).
-spec emit_overwrites_existing_file_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_overwrites_existing_file_test() ->
    emitter_test:emit_overwrites_existing_file_test().

-file("test\\nqcc_test.gleam", 221).
-spec compile_lex_stage_valid_source_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_lex_stage_valid_source_test() ->
    compiler_test:compile_lex_stage_valid_source_test().

-file("test\\nqcc_test.gleam", 225).
-spec compile_parse_stage_valid_source_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_parse_stage_valid_source_test() ->
    compiler_test:compile_parse_stage_valid_source_test().

-file("test\\nqcc_test.gleam", 229).
-spec compile_codegen_stage_valid_source_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_codegen_stage_valid_source_test() ->
    compiler_test:compile_codegen_stage_valid_source_test().

-file("test\\nqcc_test.gleam", 233).
-spec compile_assembly_stage_valid_source_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_assembly_stage_valid_source_test() ->
    compiler_test:compile_assembly_stage_valid_source_test().

-file("test\\nqcc_test.gleam", 237).
-spec compile_executable_stage_valid_source_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_executable_stage_valid_source_test() ->
    compiler_test:compile_executable_stage_valid_source_test().

-file("test\\nqcc_test.gleam", 241).
-spec compile_macos_platform_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_macos_platform_test() ->
    compiler_test:compile_macos_platform_test().

-file("test\\nqcc_test.gleam", 245).
-spec compile_file_not_found_error_test() -> compiler:compile_error().
compile_file_not_found_error_test() ->
    compiler_test:compile_file_not_found_error_test().

-file("test\\nqcc_test.gleam", 249).
-spec compile_lex_error_invalid_character_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_lex_error_invalid_character_test() ->
    compiler_test:compile_lex_error_invalid_character_test().

-file("test\\nqcc_test.gleam", 253).
-spec compile_parse_error_invalid_syntax_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_parse_error_invalid_syntax_test() ->
    compiler_test:compile_parse_error_invalid_syntax_test().

-file("test\\nqcc_test.gleam", 257).
-spec compile_parse_error_missing_semicolon_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_parse_error_missing_semicolon_test() ->
    compiler_test:compile_parse_error_missing_semicolon_test().

-file("test\\nqcc_test.gleam", 261).
-spec compile_empty_file_test() -> {ok, nil} | {error, simplifile:file_error()}.
compile_empty_file_test() ->
    compiler_test:compile_empty_file_test().

-file("test\\nqcc_test.gleam", 265).
-spec compile_whitespace_only_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_whitespace_only_test() ->
    compiler_test:compile_whitespace_only_test().

-file("test\\nqcc_test.gleam", 269).
-spec compile_different_function_names_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_different_function_names_test() ->
    compiler_test:compile_different_function_names_test().

-file("test\\nqcc_test.gleam", 273).
-spec compile_multiple_stages_same_file_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
compile_multiple_stages_same_file_test() ->
    compiler_test:compile_multiple_stages_same_file_test().
