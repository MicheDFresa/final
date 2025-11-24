-module(tacky_scaffold_test).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "test/tacky_scaffold_test.gleam").
-export([tacky_program_to_string_test/0]).

-file("test/tacky_scaffold_test.gleam", 5).
-spec tacky_program_to_string_test() -> nil.
tacky_program_to_string_test() ->
    P = {program,
        [{label, <<"start"/utf8>>},
            {move, {imm, 1}, {reg, <<"r1"/utf8>>}},
            {neg, {reg, <<"r1"/utf8>>}, {reg, <<"r2"/utf8>>}},
            {jump, <<"end"/utf8>>},
            {label, <<"end"/utf8>>}]},
    S = tacky:program_to_string(P),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"label start"/utf8>>)
    ),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"mov 1, r1"/utf8>>)
    ),
    gleeunit@should:be_true(
        gleam_stdlib:contains_string(S, <<"neg r1 -> r2"/utf8>>)
    ).
