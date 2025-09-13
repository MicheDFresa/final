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
  let filename = "ast_output_constant.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: foo\n  Return:\n    Constant: 100\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}

pub fn print_program_output_empty_function_test() {
  let program = ast.Program(ast.Function("empty", ast.NoOp))
  let filename = "ast_output_empty.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: empty\n  NoOp\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}

pub fn print_program_output_multiple_instructions_test() {
  let program = ast.Program(ast.Function(
    "multi",
    ast.Block([
      ast.Return(ast.Constant(1)),
      ast.Return(ast.Constant(2))
    ])
  ))
  let filename = "ast_output_multi.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: multi\n  Block:\n    Return:\n      Constant: 1\n    Return:\n      Constant: 2\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}

pub fn print_program_output_expression_test() {
  let program = ast.Program(ast.Function(
    "expr",
    ast.Return(ast.BinaryOp("+", ast.Constant(5), ast.Constant(7)))
  ))
  let filename = "ast_output_expr.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: expr\n  Return:\n    BinaryOp: +\n      Constant: 5\n      Constant: 7\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}

pub fn print_program_output_multiple_functions_test() {
  let program = ast.Program([
    ast.Function("first", ast.Return(ast.Constant(10))),
    ast.Function("second", ast.Return(ast.Constant(20)))
  ])
  let filename = "ast_output_funcs.txt"
  ast_printer.write_program_to_file(program, filename)
  let expected = "Function: first\n  Return:\n    Constant: 10\nFunction: second\n  Return:\n    Constant: 20\n"
  case simplifile.read(filename) {
    Ok(actual) -> should.equal(actual, expected)
    Error(_) -> should.be_true(False)
  }
}

