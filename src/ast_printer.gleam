import ast.{
  type Expression, type FunctionDefinition, type Program, type Statement,
}

import gleam/int
import gleam/io
import gleam/string
import simplifile

/// Writes the entire AST of a program to a file
///
/// File output strategy:
/// - Converts the Program data structure into a string representation
/// - Writes the resulting string to the specified file
/// - Handles possible file writing errors and reports them to the console
///
/// Parameters:
/// - program: the AST to serialize
/// - filename: target file path where AST will be written
pub fn write_program_to_file(program: Program, filename: String) {
  let output = program_to_string(program)

  case simplifile.write(filename, output) {
    Ok(_) -> Nil
    Error(e) -> io.println("Error writing AST to file: " <> string.inspect(e))
  }
}

/// Attempt to write the serialized AST to file
/// Converts a Program AST node into a string representation
///
/// Serialization strategy:
/// - Converts the top-level Program node into its contained function string
/// - Ensures consistent formatting for function representation
fn program_to_string(program: Program) -> String {
  case program {
    ast.Program(func) -> function_to_string(func)
  }
}

/// Converts a FunctionDefinition AST node into a string representation
///
/// Function serialization strategy:
/// - Includes function name
/// - Converts the function body statement to string with indentation
///
/// Parameters:
/// - func: the function AST node to serialize
fn function_to_string(func: FunctionDefinition) -> String {
  case func {
    ast.Function(name, body) ->
      "Function: " <> name <> "\n" <> statement_to_string(body, 2)
  }
}

/// Converts a Statement AST node into a string representation with indentation
///
/// Statement serialization strategy:
/// - Uses indentation for readability
/// - Supports Return statements by converting contained expressions
///
/// Parameters:
/// - statement: the AST statement node to serialize
/// - indent: current indentation level for nested formatting
fn statement_to_string(statement: Statement, indent: Int) -> String {
  let pad = string.repeat(" ", indent)

  case statement {
    ast.Return(expr) ->
      pad <> "Return:\n" <> expression_to_string(expr, indent + 2)
  }
}

/// Converts an Expression AST node into a string representation with indentation
///
/// Expression serialization strategy:
/// - Uses indentation to maintain nested structure
/// - Supports constant integer expressions
///
/// Parameters:
/// - expr: the AST expression node to serialize
/// - indent: current indentation level for formatting
fn expression_to_string(expr: Expression, indent: Int) -> String {
  let pad = string.repeat(" ", indent)

  case expr {
    ast.Constant(i) -> pad <> "Constant: " <> int.to_string(i) <> "\n"
    ast.Unary(op, e) -> {
      let opname = case op {
        ast.Negate -> "-"
        ast.Complement -> "~"
      }
      pad <> "Unary: " <> opname <> "\n" <> expression_to_string(e, indent + 2)
    }
    ast.Binary(op, l, r) -> {
      let opname = case op {
        ast.Add -> "+"
        ast.Subtract -> "-"
        ast.Multiply -> "*"
        ast.Divide -> "/"
        ast.Remainder -> "%"
      }
      pad
      <> "Binary: "
      <> opname
      <> "\n"
      <> expression_to_string(l, indent + 2)
      <> expression_to_string(r, indent + 2)
    }
  }
}
