-module(codegen_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test/codegen_test.gleam").
-export([generate_simple_function_test/0, generate_function_with_zero_return_test/0, generate_function_with_different_name_test/0, generate_function_with_large_number_test/0, generate_function_with_negative_number_test/0, generate_preserves_function_name_test/0, generate_creates_correct_instruction_count_test/0, generate_first_instruction_is_mov_test/0, generate_second_instruction_is_ret_test/0, generate_mov_uses_immediate_operand_test/0, generate_mov_targets_register_test/0, codegen_unary_negate_test/0, codegen_unary_complement_test/0]).

-file("test/codegen_test.gleam", 7).
-spec generate_simple_function_test() -> nil.
generate_simple_function_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 42}}}},
    _pipe = codegen:generate(Program),
    gleeunit@should:equal(
        _pipe,
        {program,
            {function, <<"main"/utf8>>, [{mov, {imm, 42}, register}, ret]}}
    ).

-file("test/codegen_test.gleam", 22).
-spec generate_function_with_zero_return_test() -> nil.
generate_function_with_zero_return_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 0}}}},
    _pipe = codegen:generate(Program),
    gleeunit@should:equal(
        _pipe,
        {program, {function, <<"main"/utf8>>, [{mov, {imm, 0}, register}, ret]}}
    ).

-file("test/codegen_test.gleam", 37).
-spec generate_function_with_different_name_test() -> nil.
generate_function_with_different_name_test() ->
    Program = {program, {function, <<"foo"/utf8>>, {return, {constant, 100}}}},
    _pipe = codegen:generate(Program),
    gleeunit@should:equal(
        _pipe,
        {program,
            {function, <<"foo"/utf8>>, [{mov, {imm, 100}, register}, ret]}}
    ).

-file("test/codegen_test.gleam", 52).
-spec generate_function_with_large_number_test() -> nil.
generate_function_with_large_number_test() ->
    Program = {program, {function, <<"test"/utf8>>, {return, {constant, 999}}}},
    _pipe = codegen:generate(Program),
    gleeunit@should:equal(
        _pipe,
        {program,
            {function, <<"test"/utf8>>, [{mov, {imm, 999}, register}, ret]}}
    ).

-file("test/codegen_test.gleam", 67).
-spec generate_function_with_negative_number_test() -> nil.
generate_function_with_negative_number_test() ->
    Program = {program,
        {function, <<"negative"/utf8>>, {return, {constant, -1}}}},
    _pipe = codegen:generate(Program),
    gleeunit@should:equal(
        _pipe,
        {program,
            {function, <<"negative"/utf8>>, [{mov, {imm, -1}, register}, ret]}}
    ).

-file("test/codegen_test.gleam", 85).
-spec generate_preserves_function_name_test() -> nil.
generate_preserves_function_name_test() ->
    Program = {program,
        {function, <<"my_function_name"/utf8>>, {return, {constant, 1}}}},
    Result = codegen:generate(Program),
    case Result of
        {program, {function, Function_name, _}} ->
            _pipe = Function_name,
            gleeunit@should:equal(_pipe, <<"my_function_name"/utf8>>)
    end.

-file("test/codegen_test.gleam", 99).
-spec generate_creates_correct_instruction_count_test() -> nil.
generate_creates_correct_instruction_count_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 42}}}},
    Result = codegen:generate(Program),
    case Result of
        {program, {function, _, Instructions}} ->
            Length = begin
                _pipe = Instructions,
                erlang:length(_pipe)
            end,
            _pipe@1 = Length,
            gleeunit@should:equal(_pipe@1, 2)
    end.

-file("test/codegen_test.gleam", 112).
-spec generate_first_instruction_is_mov_test() -> nil.
generate_first_instruction_is_mov_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 42}}}},
    Result = codegen:generate(Program),
    case Result of
        {program, {function, _, [First, _]}} ->
            case First of
                {mov, _, _} ->
                    gleeunit@should:be_true(true);

                _ ->
                    gleeunit@should:be_true(false)
            end;

        _ ->
            gleeunit@should:be_true(false)
    end.

-file("test/codegen_test.gleam", 127).
-spec generate_second_instruction_is_ret_test() -> nil.
generate_second_instruction_is_ret_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 42}}}},
    Result = codegen:generate(Program),
    case Result of
        {program, {function, _, [_, Second]}} ->
            case Second of
                ret ->
                    gleeunit@should:be_true(true);

                _ ->
                    gleeunit@should:be_true(false)
            end;

        _ ->
            gleeunit@should:be_true(false)
    end.

-file("test/codegen_test.gleam", 142).
-spec generate_mov_uses_immediate_operand_test() -> nil.
generate_mov_uses_immediate_operand_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 123}}}},
    Result = codegen:generate(Program),
    case Result of
        {program, {function, _, [First, _]}} ->
            case First of
                {mov, {imm, Value}, register} ->
                    _pipe = Value,
                    gleeunit@should:equal(_pipe, 123);

                _ ->
                    gleeunit@should:be_true(false)
            end;

        _ ->
            gleeunit@should:be_true(false)
    end.

-file("test/codegen_test.gleam", 158).
-spec generate_mov_targets_register_test() -> nil.
generate_mov_targets_register_test() ->
    Program = {program, {function, <<"main"/utf8>>, {return, {constant, 42}}}},
    Result = codegen:generate(Program),
    case Result of
        {program, {function, _, [First, _]}} ->
            case First of
                {mov, {imm, _}, register} ->
                    gleeunit@should:be_true(true);

                _ ->
                    gleeunit@should:be_true(false)
            end;

        _ ->
            gleeunit@should:be_true(false)
    end.

-file("test/codegen_test.gleam", 173).
-spec codegen_unary_negate_test() -> nil.
codegen_unary_negate_test() ->
    Program = {program,
        {function, <<"main"/utf8>>, {return, {unary, negate, {constant, 42}}}}},
    Asm = codegen:generate(Program),
    case Asm of
        {program, {function, _, Instructions}} ->
            case Instructions of
                [{mov, {imm, V}, register}, ret] ->
                    _pipe = V,
                    gleeunit@should:equal(_pipe, -42);

                _ ->
                    gleeunit@should:be_true(false)
            end
    end.

-file("test/codegen_test.gleam", 191).
-spec codegen_unary_complement_test() -> nil.
codegen_unary_complement_test() ->
    Program = {program,
        {function,
            <<"main"/utf8>>,
            {return, {unary, complement, {constant, 5}}}}},
    Asm = codegen:generate(Program),
    case Asm of
        {program, {function, _, Instructions}} ->
            case Instructions of
                [{mov, {imm, V}, register}, ret] ->
                    _pipe = V,
                    gleeunit@should:equal(_pipe, -6);

                _ ->
                    gleeunit@should:be_true(false)
            end
    end.
