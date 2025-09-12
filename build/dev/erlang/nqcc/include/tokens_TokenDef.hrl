-record(token_def, {
    re :: gleam@regexp:regexp(),
    converter :: fun((binary()) -> tokens:token())
}).
