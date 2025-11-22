import ast
import ast_printer
import gleam/string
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

pub fn print_program_unary_negate_test() {
  let program =
    ast.Program(ast.Function(
      "main",
      ast.Return(ast.Unary(ast.Negate, ast.Constant(42))),
    ))
  let filename = "ast_unary_neg.txt"
  ast_printer.write_program_to_file(program, filename)
  case simplifile.read(filename) {
    Ok(actual) -> {
      should.be_true(string.contains(actual, "Unary: -"))
      should.be_true(string.contains(actual, "Constant: 42"))
    }
    Error(_) -> should.be_true(False)
  }
}

pub fn print_program_unary_complement_test() {
  let program =
    ast.Program(ast.Function(
      "main",
      ast.Return(ast.Unary(ast.Complement, ast.Constant(5))),
    ))
  let filename = "ast_unary_comp.txt"
  ast_printer.write_program_to_file(program, filename)
  case simplifile.read(filename) {
    Ok(actual) -> {
      should.be_true(string.contains(actual, "Unary: ~"))
      should.be_true(string.contains(actual, "Constant: 5"))
    }
    Error(_) -> should.be_true(False)
  }
}
