import ast
import gleam/string
import gleeunit/should
import tacky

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
