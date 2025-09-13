-module(emitter_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test\\emitter_test.gleam").
-export([emit_simple_assembly_test/0, emit_creates_file_with_content_test/0, emit_different_function_names_test/0, emit_different_immediate_values_test/0, emit_negative_immediate_values_test/0, emit_macos_platform_test/0, emit_creates_proper_s_extension_test/0, emit_overwrites_existing_file_test/0]).

-file("test\\emitter_test.gleam", 8).
-spec emit_simple_assembly_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_simple_assembly_test() ->
    Asm = {program,
        {function, <<"main"/utf8>>, [{mov, {imm, 42}, register}, ret]}},
    Test_file = <<"test_output.s"/utf8>>,
    _ = simplifile_erl:delete(Test_file),
    _pipe = emitter:emit(Test_file, Asm, linux),
    gleeunit@should:be_ok(_pipe),
    _pipe@1 = simplifile:read(Test_file),
    gleeunit@should:be_ok(_pipe@1),
    _ = simplifile_erl:delete(Test_file).

-file("test\\emitter_test.gleam", 33).
-spec emit_creates_file_with_content_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_creates_file_with_content_test() ->
    Asm = {program,
        {function, <<"main"/utf8>>, [{mov, {imm, 0}, register}, ret]}},
    Test_file = <<"test_content.s"/utf8>>,
    _ = simplifile_erl:delete(Test_file),
    _pipe = emitter:emit(Test_file, Asm, linux),
    gleeunit@should:be_ok(_pipe),
    case simplifile:read(Test_file) of
        {ok, Content} ->
            _pipe@1 = gleam_stdlib:contains_string(Content, <<"main"/utf8>>),
            gleeunit@should:be_true(_pipe@1),
            _pipe@2 = gleam_stdlib:contains_string(Content, <<"mov"/utf8>>),
            gleeunit@should:be_true(_pipe@2),
            _pipe@3 = gleam_stdlib:contains_string(Content, <<"ret"/utf8>>),
            gleeunit@should:be_true(_pipe@3);

        {error, _} ->
            gleeunit@should:be_true(false)
    end,
    _ = simplifile_erl:delete(Test_file).

-file("test\\emitter_test.gleam", 67).
-spec emit_different_function_names_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_different_function_names_test() ->
    Asm = {program,
        {function, <<"foo"/utf8>>, [{mov, {imm, 100}, register}, ret]}},
    Test_file = <<"test_foo.s"/utf8>>,
    _ = simplifile_erl:delete(Test_file),
    _pipe = emitter:emit(Test_file, Asm, linux),
    gleeunit@should:be_ok(_pipe),
    case simplifile:read(Test_file) of
        {ok, Content} ->
            _pipe@1 = gleam_stdlib:contains_string(Content, <<"foo"/utf8>>),
            gleeunit@should:be_true(_pipe@1);

        {error, _} ->
            gleeunit@should:be_true(false)
    end,
    _ = simplifile_erl:delete(Test_file).

-file("test\\emitter_test.gleam", 97).
-spec emit_different_immediate_values_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_different_immediate_values_test() ->
    Asm = {program,
        {function, <<"test"/utf8>>, [{mov, {imm, 999}, register}, ret]}},
    Test_file = <<"test_immediate.s"/utf8>>,
    _ = simplifile_erl:delete(Test_file),
    _pipe = emitter:emit(Test_file, Asm, linux),
    gleeunit@should:be_ok(_pipe),
    case simplifile:read(Test_file) of
        {ok, Content} ->
            _pipe@1 = gleam_stdlib:contains_string(Content, <<"999"/utf8>>),
            gleeunit@should:be_true(_pipe@1);

        {error, _} ->
            gleeunit@should:be_true(false)
    end,
    _ = simplifile_erl:delete(Test_file).

-file("test\\emitter_test.gleam", 127).
-spec emit_negative_immediate_values_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_negative_immediate_values_test() ->
    Asm = {program,
        {function, <<"negative"/utf8>>, [{mov, {imm, -1}, register}, ret]}},
    Test_file = <<"test_negative.s"/utf8>>,
    _ = simplifile_erl:delete(Test_file),
    _pipe = emitter:emit(Test_file, Asm, linux),
    gleeunit@should:be_ok(_pipe),
    case simplifile:read(Test_file) of
        {ok, Content} ->
            _pipe@1 = gleam_stdlib:contains_string(Content, <<"-1"/utf8>>),
            gleeunit@should:be_true(_pipe@1);

        {error, _} ->
            gleeunit@should:be_true(false)
    end,
    _ = simplifile_erl:delete(Test_file).

-file("test\\emitter_test.gleam", 157).
-spec emit_macos_platform_test() -> {ok, nil} | {error, simplifile:file_error()}.
emit_macos_platform_test() ->
    Asm = {program,
        {function, <<"main"/utf8>>, [{mov, {imm, 42}, register}, ret]}},
    Test_file = <<"test_macos.s"/utf8>>,
    _ = simplifile_erl:delete(Test_file),
    _pipe = emitter:emit(Test_file, Asm, o_s_x),
    gleeunit@should:be_ok(_pipe),
    _pipe@1 = simplifile:read(Test_file),
    gleeunit@should:be_ok(_pipe@1),
    _ = simplifile_erl:delete(Test_file).

-file("test\\emitter_test.gleam", 182).
-spec emit_creates_proper_s_extension_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_creates_proper_s_extension_test() ->
    Asm = {program,
        {function, <<"main"/utf8>>, [{mov, {imm, 42}, register}, ret]}},
    Test_file = <<"test_program.s"/utf8>>,
    _ = simplifile_erl:delete(Test_file),
    _pipe = emitter:emit(Test_file, Asm, linux),
    gleeunit@should:be_ok(_pipe),
    _pipe@1 = simplifile:read(Test_file),
    gleeunit@should:be_ok(_pipe@1),
    _ = simplifile_erl:delete(Test_file).

-file("test\\emitter_test.gleam", 207).
-spec emit_overwrites_existing_file_test() -> {ok, nil} |
    {error, simplifile:file_error()}.
emit_overwrites_existing_file_test() ->
    Asm1 = {program,
        {function, <<"first"/utf8>>, [{mov, {imm, 1}, register}, ret]}},
    Asm2 = {program,
        {function, <<"second"/utf8>>, [{mov, {imm, 2}, register}, ret]}},
    Test_file = <<"test_overwrite.s"/utf8>>,
    _ = simplifile_erl:delete(Test_file),
    _pipe = emitter:emit(Test_file, Asm1, linux),
    gleeunit@should:be_ok(_pipe),
    _pipe@1 = emitter:emit(Test_file, Asm2, linux),
    gleeunit@should:be_ok(_pipe@1),
    case simplifile:read(Test_file) of
        {ok, Content} ->
            _pipe@2 = gleam_stdlib:contains_string(Content, <<"second"/utf8>>),
            gleeunit@should:be_true(_pipe@2),
            _pipe@3 = gleam_stdlib:contains_string(Content, <<"2"/utf8>>),
            gleeunit@should:be_true(_pipe@3);

        {error, _} ->
            gleeunit@should:be_true(false)
    end,
    _ = simplifile_erl:delete(Test_file).
