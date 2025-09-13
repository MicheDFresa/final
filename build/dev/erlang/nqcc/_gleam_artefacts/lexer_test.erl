-module(lexer_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test\\lexer_test.gleam").
-export([lex_empty_input_test/0, lex_simple_return_statement_test/0, lex_function_definition_test/0, lex_with_whitespace_test/0, lex_identifiers_test/0, lex_integer_literals_test/0, lex_keywords_test/0, lex_punctuation_test/0, lex_mixed_tokens_test/0, lex_newlines_and_tabs_test/0, lex_arithmetic_expressions_test/0, lex_void_function_test/0, lex_large_numbers_test/0, lex_error_invalid_character_test/0, lex_error_invalid_token_test/0]).

-file("test\\lexer_test.gleam", 5).
-spec lex_empty_input_test() -> nil.
lex_empty_input_test() ->
    _pipe = lexer:lex(<<""/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(_pipe@1, []).

-file("test\\lexer_test.gleam", 11).
-spec lex_simple_return_statement_test() -> nil.
lex_simple_return_statement_test() ->
    _pipe = lexer:lex(<<"return 42;"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(_pipe@1, [k_w_return, {constant, 42}, semicolon]).

-file("test\\lexer_test.gleam", 21).
-spec lex_function_definition_test() -> nil.
lex_function_definition_test() ->
    _pipe = lexer:lex(<<"int main(void) { return 0; }"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        [k_w_int,
            {identifier, <<"main"/utf8>>},
            open_paren,
            k_w_void,
            close_paren,
            open_brace,
            k_w_return,
            {constant, 0},
            semicolon,
            close_brace]
    ).

-file("test\\lexer_test.gleam", 38).
-spec lex_with_whitespace_test() -> nil.
lex_with_whitespace_test() ->
    _pipe = lexer:lex(<<"  int   main  ( void )  {  return  42  ;  }  "/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        [k_w_int,
            {identifier, <<"main"/utf8>>},
            open_paren,
            k_w_void,
            close_paren,
            open_brace,
            k_w_return,
            {constant, 42},
            semicolon,
            close_brace]
    ).

-file("test\\lexer_test.gleam", 55).
-spec lex_identifiers_test() -> nil.
lex_identifiers_test() ->
    _pipe = lexer:lex(<<"foo bar_baz test123"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        [{identifier, <<"foo"/utf8>>},
            {identifier, <<"bar_baz"/utf8>>},
            {identifier, <<"test123"/utf8>>}]
    ).

-file("test\\lexer_test.gleam", 65).
-spec lex_integer_literals_test() -> nil.
lex_integer_literals_test() ->
    _pipe = lexer:lex(<<"0 42 123"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        [{constant, 0}, {constant, 42}, {constant, 123}]
    ).

-file("test\\lexer_test.gleam", 75).
-spec lex_keywords_test() -> nil.
lex_keywords_test() ->
    _pipe = lexer:lex(<<"int return void"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(_pipe@1, [k_w_int, k_w_return, k_w_void]).

-file("test\\lexer_test.gleam", 85).
-spec lex_punctuation_test() -> nil.
lex_punctuation_test() ->
    _pipe = lexer:lex(<<"(){};"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        [open_paren, close_paren, open_brace, close_brace, semicolon]
    ).

-file("test\\lexer_test.gleam", 97).
-spec lex_mixed_tokens_test() -> nil.
lex_mixed_tokens_test() ->
    _pipe = lexer:lex(<<"int foo(int x) { return x; }"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        [k_w_int,
            {identifier, <<"foo"/utf8>>},
            open_paren,
            k_w_int,
            {identifier, <<"x"/utf8>>},
            close_paren,
            open_brace,
            k_w_return,
            {identifier, <<"x"/utf8>>},
            semicolon,
            close_brace]
    ).

-file("test\\lexer_test.gleam", 115).
-spec lex_newlines_and_tabs_test() -> nil.
lex_newlines_and_tabs_test() ->
    _pipe = lexer:lex(<<"int\n\tmain(void)\n{\n\treturn\t42;\n}"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        [k_w_int,
            {identifier, <<"main"/utf8>>},
            open_paren,
            k_w_void,
            close_paren,
            open_brace,
            k_w_return,
            {constant, 42},
            semicolon,
            close_brace]
    ).

-file("test\\lexer_test.gleam", 132).
-spec lex_arithmetic_expressions_test() -> nil.
lex_arithmetic_expressions_test() ->
    _pipe = lexer:lex(<<"int x; return 123;"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        [k_w_int,
            {identifier, <<"x"/utf8>>},
            semicolon,
            k_w_return,
            {constant, 123},
            semicolon]
    ).

-file("test\\lexer_test.gleam", 145).
-spec lex_void_function_test() -> nil.
lex_void_function_test() ->
    _pipe = lexer:lex(<<"void test(void) { return; }"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        [k_w_void,
            {identifier, <<"test"/utf8>>},
            open_paren,
            k_w_void,
            close_paren,
            open_brace,
            k_w_return,
            semicolon,
            close_brace]
    ).

-file("test\\lexer_test.gleam", 161).
-spec lex_large_numbers_test() -> nil.
lex_large_numbers_test() ->
    _pipe = lexer:lex(<<"return 999999;"/utf8>>),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(_pipe@1, [k_w_return, {constant, 999999}, semicolon]).

-file("test\\lexer_test.gleam", 171).
-spec lex_error_invalid_character_test() -> lexer:lex_error().
lex_error_invalid_character_test() ->
    _pipe = lexer:lex(<<"int main() { return @; }"/utf8>>),
    gleeunit@should:be_error(_pipe).

-file("test\\lexer_test.gleam", 176).
-spec lex_error_invalid_token_test() -> lexer:lex_error().
lex_error_invalid_token_test() ->
    _pipe = lexer:lex(<<"int main() { return $invalid; }"/utf8>>),
    gleeunit@should:be_error(_pipe).
