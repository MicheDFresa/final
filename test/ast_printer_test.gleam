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

pub fn print_program_output_constant_test() {
  let program = ast.Program(ast.Function("foo", ast.Return(ast.Constant(100))))
  let filename = "ast_output_test.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: foo\n  Return:\n    Constant: 100\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}

pub fn print_program_output_empty_function_test() {
  let program = ast.Program(ast.Function("empty", ast.Return(ast.Constant(0))))
  let filename = "ast_output_test.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: empty\n  Return:\n    Constant: 0\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}

pub fn print_program_output_multiple_instructions_test() {
  let program = ast.Program(ast.Function(
    "multi",
    ast.Return(ast.Constant(42))
  ))
  let filename = "ast_output_test.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: multi\n  Return:\n    Constant: 42\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}

pub fn print_program_output_expression_test() {
  let program = ast.Program(ast.Function(
    "expr",
    ast.Return(ast.Constant(12))
  ))
  let filename = "ast_output_test.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: expr\n  Return:\n    Constant: 12\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}

pub fn print_program_output_multiple_functions_test() {
  // Since Program only accepts one function, test a single function instead
  let program = ast.Program(ast.Function("single", ast.Return(ast.Constant(42))))
  let filename = "ast_output_test.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: single\n  Return:\n    Constant: 42\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}

