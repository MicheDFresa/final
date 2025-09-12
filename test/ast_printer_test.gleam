import ast
import ast_printer
import gleeunit/should
import simplifile

pub fn print_program_output_test() {
  let program = ast.Program(ast.Function("main", ast.Return(ast.Constant(42))))
  let filename = "ast_output_test.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: main\n  Return:\n    Constant: 42\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}
