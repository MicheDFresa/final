import assembly
import ast
import gleam/int
import gleam/list
import gleam/string

pub type Instr {
  Move(src: Operand, dst: Operand)
  Add(a: Operand, b: Operand, dst: Operand)
  Sub(a: Operand, b: Operand, dst: Operand)
  Mul(a: Operand, b: Operand, dst: Operand)
  Div(a: Operand, b: Operand, dst: Operand)
  Rem(a: Operand, b: Operand, dst: Operand)
  Neg(src: Operand, dst: Operand)
  Label(name: String)
  Jump(name: String)
}

pub type Operand {
  Reg(String)
  Imm(Int)
}

pub type Program {
  Program(List(Instr))
}

pub fn operand_to_string(op: Operand) -> String {
  case op {
    Reg(r) -> r
    Imm(i) -> int.to_string(i)
  }
}

pub fn instr_to_string(i: Instr) -> String {
  case i {
    Move(src, dst) ->
      "mov " <> operand_to_string(src) <> ", " <> operand_to_string(dst)
    Add(a, b, dst) ->
      "add "
      <> operand_to_string(a)
      <> ", "
      <> operand_to_string(b)
      <> " -> "
      <> operand_to_string(dst)
    Sub(a, b, dst) ->
      "sub "
      <> operand_to_string(a)
      <> ", "
      <> operand_to_string(b)
      <> " -> "
      <> operand_to_string(dst)
    Mul(a, b, dst) ->
      "mul "
      <> operand_to_string(a)
      <> ", "
      <> operand_to_string(b)
      <> " -> "
      <> operand_to_string(dst)
    Div(a, b, dst) ->
      "div "
      <> operand_to_string(a)
      <> ", "
      <> operand_to_string(b)
      <> " -> "
      <> operand_to_string(dst)
    Rem(a, b, dst) ->
      "rem "
      <> operand_to_string(a)
      <> ", "
      <> operand_to_string(b)
      <> " -> "
      <> operand_to_string(dst)
    Neg(src, dst) ->
      "neg " <> operand_to_string(src) <> " -> " <> operand_to_string(dst)
    Label(name) -> "label " <> name
    Jump(name) -> "jump " <> name
  }
}

pub fn program_to_string(p: Program) -> String {
  case p {
    Program(instrs) ->
      instrs
      |> list.map(instr_to_string)
      |> string.join("\n")
  }
}

// Lowering helpers and AST -> Tacky lowering
pub type LowerResult {
  Result(instrs: List(Instr), next: Int)
}

fn fresh_tmp(n: Int) -> String {
  "t" <> int.to_string(n)
}

pub fn lower_program(p: ast.Program) -> Program {
  case p {
    ast.Program(func) -> {
      case func {
        ast.Function(_, body) -> {
          let res = lower_statement(body, 0)
          case res {
            Result(instrs, _) -> {
              let with_entry = list.append([Label("entry")], instrs)
              let with_exit = list.append(with_entry, [Label("exit")])
              Program(with_exit)
            }
          }
        }
      }
    }
  }
}

fn lower_statement(s: ast.Statement, next_tmp: Int) -> LowerResult {
  case s {
    ast.Return(expr) -> lower_return(expr, next_tmp)
  }
}

fn lower_return(expr: ast.Expression, next_tmp: Int) -> LowerResult {
  case expr {
    ast.Constant(i) -> {
      Result([Move(Imm(i), Reg("ret")), Jump("exit")], next_tmp)
    }

    ast.Binary(op, left, right) -> {
      // Delegate to lower_expression and then move last temp into ret
      case lower_expression(ast.Binary(op, left, right), next_tmp) {
        Result(instrs, next1) -> {
          // If lowering produced an immediate move into a temp, collapse it into ret
          case instrs {
            [Move(Imm(v), Reg(_)), ..] ->
              Result([Move(Imm(v), Reg("ret")), Jump("exit")], next1)
            _ -> {
              // The result of lower_expression will be in r(next1 - 1)
              let src = Reg("r" <> int.to_string(next1 - 1))
              let full =
                list.append(instrs, [Move(src, Reg("ret")), Jump("exit")])
              Result(full, next1)
            }
          }
        }
      }
    }

    ast.Unary(op, inner) -> {
      case inner {
        ast.Constant(i) -> {
          let v = case op {
            ast.Negate -> -i
            ast.Complement -> -i - 1
          }
          Result([Move(Imm(v), Reg("ret")), Jump("exit")], next_tmp)
        }

        _ -> {
          let tmp_name = fresh_tmp(next_tmp)
          case lower_expression(inner, next_tmp + 1) {
            Result(inner_instrs, next1) -> {
              let op_instr = case op {
                ast.Negate -> Neg(Reg(tmp_name), Reg("ret"))
                ast.Complement -> Neg(Reg(tmp_name), Reg("ret"))
              }
              let extra = case op {
                ast.Complement -> [Sub(Imm(1), Reg("ret"), Reg("ret"))]
                _ -> []
              }
              let rest1 = list.append([op_instr], extra)
              let rest2 = list.append(rest1, [Jump("exit")])
              let full = list.append(inner_instrs, rest2)
              Result(full, next1)
            }
          }
        }
      }
    }
  }
}

fn lower_expression(e: ast.Expression, next_tmp: Int) -> LowerResult {
  case e {
    ast.Constant(i) -> {
      Result([Move(Imm(i), Reg("r" <> int.to_string(next_tmp)))], next_tmp + 1)
    }
    ast.Binary(op, left, right) -> {
      // constant folding for binary ops on immediates
      case left, right {
        ast.Constant(a), ast.Constant(b) -> {
          let v = case op {
            ast.Add -> a + b
            ast.Subtract -> a - b
            ast.Multiply -> a * b
            ast.Divide -> a / b
            ast.Remainder -> a % b
          }
          Result(
            [Move(Imm(v), Reg("r" <> int.to_string(next_tmp)))],
            next_tmp + 1,
          )
        }
        _, _ -> {
          // lower left, then right, then emit op into new dst
          case lower_expression(left, next_tmp) {
            Result(lhs_instrs, next1) -> {
              case lower_expression(right, next1) {
                Result(rhs_instrs, next2) -> {
                  let a_reg = Reg("r" <> int.to_string(next1 - 1))
                  let b_reg = Reg("r" <> int.to_string(next2 - 1))
                  let dst = Reg("r" <> int.to_string(next2))
                  let instr = case op {
                    ast.Add -> Add(a_reg, b_reg, dst)
                    ast.Subtract -> Sub(a_reg, b_reg, dst)
                    ast.Multiply -> Mul(a_reg, b_reg, dst)
                    ast.Divide -> Div(a_reg, b_reg, dst)
                    ast.Remainder -> Rem(a_reg, b_reg, dst)
                  }
                  Result(
                    list.append(list.append(lhs_instrs, rhs_instrs), [instr]),
                    next2 + 1,
                  )
                }
              }
            }
          }
        }
      }
    }
    ast.Unary(op, inner) -> {
      case inner {
        ast.Constant(i) -> {
          let v = case op {
            ast.Negate -> -i
            ast.Complement -> -i - 1
          }
          Result(
            [Move(Imm(v), Reg("r" <> int.to_string(next_tmp)))],
            next_tmp + 1,
          )
        }
        _ -> {
          case lower_expression(inner, next_tmp) {
            Result(inner_instrs, next1) -> {
              let dst = Reg("r" <> int.to_string(next1))
              let op_instr = case op {
                ast.Negate -> Neg(Reg("r" <> int.to_string(next1 - 1)), dst)
                ast.Complement -> Neg(Reg("r" <> int.to_string(next1 - 1)), dst)
              }
              Result(list.append(inner_instrs, [op_instr]), next1 + 1)
            }
          }
        }
      }
    }
  }
}

// Convert a tacky Program to the simplified assembly representation used by the rest of the compiler.
pub fn to_assembly(p: Program, name: String) -> assembly.Assembly {
  case p {
    Program(instrs) -> {
      // Look for a move of an immediate into the `ret` register as our return value
      let maybe =
        instrs
        |> list.filter(fn(i) {
          case i {
            Move(Imm(_), Reg("ret")) -> True
            _ -> False
          }
        })

      case maybe {
        [Move(Imm(v), Reg(_)), ..] ->
          assembly.Program(
            assembly.Function(name, [
              assembly.Mov(assembly.Imm(v), assembly.Register),
              assembly.Ret,
            ]),
          )
        _ -> assembly.Program(assembly.Function(name, [assembly.Ret]))
      }
    }
  }
}
