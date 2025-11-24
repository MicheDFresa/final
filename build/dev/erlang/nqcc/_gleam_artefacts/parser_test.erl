-module(parser_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test/parser_test.gleam").
-export([parse_empty_token_list_test/0, parse_simple_function_test/0, parse_function_with_zero_return_test/0, parse_function_with_large_number_test/0, parse_function_with_different_name_test/0, parse_error_missing_return_type_test/0, parse_error_missing_function_name_test/0, parse_error_missing_open_paren_test/0, parse_error_missing_close_paren_test/0, parse_error_missing_open_brace_test/0, parse_error_missing_close_brace_test/0, parse_error_missing_return_keyword_test/0, parse_error_missing_semicolon_test/0, parse_error_unexpected_token_test/0, parse_error_premature_end_test/0, parse_error_extra_tokens_test/0, parse_unary_negate_test/0, parse_unary_complement_test/0]).

-file("test/parser_test.gleam", 6).
-spec parse_empty_token_list_test() -> parser:parse_error().
parse_empty_token_list_test() ->
    _pipe = parser:parse([]),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 11).
-spec parse_simple_function_test() -> nil.
parse_simple_function_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        {constant, 42},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        {program, {function, <<"main"/utf8>>, {return, {constant, 42}}}}
    ).

-file("test/parser_test.gleam", 32).
-spec parse_function_with_zero_return_test() -> nil.
parse_function_with_zero_return_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        {constant, 0},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        {program, {function, <<"main"/utf8>>, {return, {constant, 0}}}}
    ).

-file("test/parser_test.gleam", 53).
-spec parse_function_with_large_number_test() -> nil.
parse_function_with_large_number_test() ->
    Tokens = [k_w_int,
        {identifier, <<"test"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        {constant, 999},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        {program, {function, <<"test"/utf8>>, {return, {constant, 999}}}}
    ).

-file("test/parser_test.gleam", 74).
-spec parse_function_with_different_name_test() -> nil.
parse_function_with_different_name_test() ->
    Tokens = [k_w_int,
        {identifier, <<"foo"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        {constant, 1},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        {program, {function, <<"foo"/utf8>>, {return, {constant, 1}}}}
    ).

-file("test/parser_test.gleam", 95).
-spec parse_error_missing_return_type_test() -> parser:parse_error().
parse_error_missing_return_type_test() ->
    Tokens = [{identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        {constant, 42},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 112).
-spec parse_error_missing_function_name_test() -> parser:parse_error().
parse_error_missing_function_name_test() ->
    Tokens = [k_w_int,
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        {constant, 42},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 129).
-spec parse_error_missing_open_paren_test() -> parser:parse_error().
parse_error_missing_open_paren_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        close_paren,
        open_brace,
        k_w_return,
        {constant, 42},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 145).
-spec parse_error_missing_close_paren_test() -> parser:parse_error().
parse_error_missing_close_paren_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        open_brace,
        k_w_return,
        {constant, 42},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 161).
-spec parse_error_missing_open_brace_test() -> parser:parse_error().
parse_error_missing_open_brace_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        k_w_return,
        {constant, 42},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 178).
-spec parse_error_missing_close_brace_test() -> parser:parse_error().
parse_error_missing_close_brace_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        {constant, 42},
        semicolon],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 195).
-spec parse_error_missing_return_keyword_test() -> parser:parse_error().
parse_error_missing_return_keyword_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        {constant, 42},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 212).
-spec parse_error_missing_semicolon_test() -> parser:parse_error().
parse_error_missing_semicolon_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        {constant, 42},
        close_brace],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 229).
-spec parse_error_unexpected_token_test() -> parser:parse_error().
parse_error_unexpected_token_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 246).
-spec parse_error_premature_end_test() -> parser:parse_error().
parse_error_premature_end_test() ->
    Tokens = [k_w_int, {identifier, <<"main"/utf8>>}],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 256).
-spec parse_error_extra_tokens_test() -> parser:parse_error().
parse_error_extra_tokens_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        {constant, 42},
        semicolon,
        close_brace,
        {identifier, <<"extra"/utf8>>}],
    _pipe = parser:parse(Tokens),
    gleeunit@should:be_error(_pipe).

-file("test/parser_test.gleam", 275).
-spec parse_unary_negate_test() -> nil.
parse_unary_negate_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        minus,
        {constant, 42},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        {program,
            {function,
                <<"main"/utf8>>,
                {return, {unary, negate, {constant, 42}}}}}
    ).

-file("test/parser_test.gleam", 300).
-spec parse_unary_complement_test() -> nil.
parse_unary_complement_test() ->
    Tokens = [k_w_int,
        {identifier, <<"main"/utf8>>},
        open_paren,
        k_w_void,
        close_paren,
        open_brace,
        k_w_return,
        tilde,
        {constant, 5},
        semicolon,
        close_brace],
    _pipe = parser:parse(Tokens),
    _pipe@1 = gleeunit@should:be_ok(_pipe),
    gleeunit@should:equal(
        _pipe@1,
        {program,
            {function,
                <<"main"/utf8>>,
                {return, {unary, complement, {constant, 5}}}}}
    ).
