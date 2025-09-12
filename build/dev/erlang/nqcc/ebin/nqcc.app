{application, nqcc, [
    {vsn, "1.0.0"},
    {applications, [argv,
                    gleam_regexp,
                    gleam_stdlib,
                    gleamyshell,
                    gleescript,
                    gleeunit,
                    glint,
                    simplifile]},
    {description, "A C compiler implementation in Gleam"},
    {modules, [ast_printer,
               ast_printer_test,
               compiler,
               compiler_test,
               nqcc,
               nqcc_test]},
    {registered, []}
]}.
