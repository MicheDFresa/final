import ast
import gleam/string
import gleeunit/should
import parser
import tacky
import tokens

pub fn tacky_program_to_string_test() {
  let p =
    tacky.Program([
      tacky.Label("entry"),
      tacky.Move(tacky.Imm(1), tacky.Reg("r0")),
      tacky.Label("exit"),
    ])

  let s = tacky.program_to_string(p)
  should.be_true(string.contains(s, "label entry"))
  should.be_true(string.contains(s, "mov 1, r0"))
  should.be_true(string.contains(s, "label exit"))
}

pub fn lower_return_constant_test() {
  let program = ast.Program(ast.Function("main", ast.Return(ast.Constant(7))))
  let lowered = tacky.lower_program(program)

  let s = tacky.program_to_string(lowered)
  should.be_true(string.contains(s, "mov 7, ret"))
  should.be_true(string.contains(s, "label exit"))
}

pub fn lower_return_unary_neg_test() {
  let program =
    ast.Program(ast.Function(
      "main",
      ast.Return(ast.Unary(ast.Negate, ast.Constant(5))),
    ))

  let lowered = tacky.lower_program(program)
  let s = tacky.program_to_string(lowered)
  // Constant folding should produce a mov of -5 into ret
  should.be_true(string.contains(s, "mov -5, ret"))
}

pub fn parse_binary_precedence_test() {
  // should parse 1 + 2 * 3 as 1 + (2 * 3)
  let tokens = [
    tokens.KWInt,
    tokens.Identifier("main"),
    tokens.OpenParen,
    tokens.KWVoid,
    tokens.CloseParen,
    tokens.OpenBrace,
    tokens.KWReturn,
    tokens.Constant(1),
    tokens.Plus,
    tokens.Constant(2),
    tokens.Star,
    tokens.Constant(3),
    tokens.Semicolon,
    tokens.CloseBrace,
  ]

  case parser.parse(tokens) {
    Ok(ast.Program(ast.Function(_, ast.Return(ast.Binary(op, _l, r))))) -> {
      case op {
        ast.Add -> should.be_true(True)
        _ -> should.be_true(False)
      }
      case r {
        ast.Binary(op2, _, _) ->
          case op2 {
            ast.Multiply -> should.be_true(True)
            _ -> should.be_true(False)
          }
        _ -> should.be_true(False)
      }
    }
    _ -> should.be_true(False)
  }
}

pub fn tacky_lower_binary_constant_test() {
  let program =
    ast.Program(ast.Function(
      "main",
      ast.Return(ast.Binary(ast.Add, ast.Constant(2), ast.Constant(3))),
    ))
  let lowered = tacky.lower_program(program)
  let s = tacky.program_to_string(lowered)
  should.be_true(string.contains(s, "mov 5, ret"))
}
