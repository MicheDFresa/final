import ast.{
  type Expression, type FunctionDefinition, type Program, type Statement,
}

import gleam/int
import gleam/io
import gleam/string
import simplifile

pub fn write_program_to_file(program: Program, filename: String) {
  let output = program_to_string(program)
  case simplifile.write(filename, output) {
    Ok(_) -> Nil
    Error(e) -> io.println("Error writing AST to file: " <> string.inspect(e))
  }
}

fn program_to_string(program: Program) -> String {
  case program {
    ast.Program(func) -> function_to_string(func)
  }
}

fn function_to_string(func: FunctionDefinition) -> String {
  case func {
    ast.Function(name, body) ->
      "Function: " <> name <> "\n" <> statement_to_string(body, 2)
  }
}

fn statement_to_string(statement: Statement, indent: Int) -> String {
  let pad = string.repeat(" ", indent)
  case statement {
    ast.Return(expr) ->
      pad <> "Return:\n" <> expression_to_string(expr, indent + 2)
  }
}

fn expression_to_string(expr: Expression, indent: Int) -> String {
  let pad = string.repeat(" ", indent)
  case expr {
    ast.Constant(i) -> pad <> "Constant: " <> int.to_string(i) <> "\n"
  }
}
