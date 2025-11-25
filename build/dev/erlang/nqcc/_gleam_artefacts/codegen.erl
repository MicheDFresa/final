-module(codegen).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src/codegen.gleam").
-export([generate/1]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-file("src/codegen.gleam", 116).
?DOC(
    " Convert AST expression to assembly operand for use in instructions\n"
    "\n"
    " Expression evaluation strategy:\n"
    " - Simple expressions (constants) become immediate operands\n"
    " - Complex expressions would generate temporary values and registers\n"
    " - Result represents \"how to access this value\" in assembly instructions\n"
    " - Operands abstract platform-specific addressing modes and formats\n"
    "\n"
    " Operand types and usage:\n"
    " - Immediate operands (Imm): literal constants embedded in instructions\n"
    " - Register operands: values stored in CPU registers\n"
    " - Memory operands: values stored in RAM (not implemented in simple compiler)\n"
    " - Each operand type has different performance and encoding characteristics\n"
    "\n"
    " Current implementation (constants only):\n"
    " - Integer literals become immediate operands for direct instruction encoding\n"
    " - No register allocation needed for simple constant expressions\n"
    " - Efficient: constants encoded directly in instruction stream\n"
    " - Foundation for more complex expression evaluation (variables, arithmetic, calls)\n"
    "\n"
    " Why operand abstraction:\n"
    " - Separates expression semantics from instruction encoding details\n"
    " - Enables different addressing modes without changing expression logic\n"
    " - Platform-independent representation (x86 vs ARM vs RISC-V differences handled later)\n"
    " - Supports future register allocation and optimization passes\n"
    " - Standard compiler design pattern: expressions → operands → machine code\n"
).
-spec convert_expression(ast:expression()) -> assembly:operand().
convert_expression(Expr) ->
    case Expr of
        {constant, I} ->
            {imm, I};

        {binary, Op, L, R} ->
            case {L, R} of
                {{constant, A}, {constant, B}} ->
                    V = case Op of
                        add ->
                            A + B;

                        subtract ->
                            A - B;

                        multiply ->
                            A * B;

                        divide ->
                            case B of
                                0 -> 0;
                                Gleam@denominator -> A div Gleam@denominator
                            end;

                        remainder ->
                            case B of
                                0 -> 0;
                                Gleam@denominator@1 -> A rem Gleam@denominator@1
                            end
                    end,
                    {imm, V};

                {_, _} ->
                    register
            end;

        {unary, Op@1, E} ->
            case convert_expression(E) of
                {imm, V@1} ->
                    case Op@1 of
                        negate ->
                            {imm, - V@1};

                        complement ->
                            {imm, - V@1 - 1}
                    end;

                _ ->
                    register
            end
    end.

-file("src/codegen.gleam", 81).
?DOC(
    " Convert AST statement to sequence of assembly instructions\n"
    "\n"
    " Statement translation patterns:\n"
    " - Return statement: evaluate expression → move to return register → return instruction\n"
    " - Each statement type maps to specific instruction patterns\n"
    " - Maintains execution semantics while lowering abstraction level\n"
    " - Handles side effects and control flow through instruction sequencing\n"
    "\n"
    " Return statement implementation:\n"
    " - Convert expression to operand (immediate value, register, or memory reference)\n"
    " - Move result to designated return register (platform calling convention)\n"
    " - Execute return instruction to transfer control back to caller\n"
    " - Two-instruction sequence: MOV + RET (standard return pattern)\n"
    "\n"
    " Why instruction sequences:\n"
    " - Complex statements may require multiple machine instructions\n"
    " - Allows optimization of instruction selection and ordering\n"
    " - Separates semantic actions from instruction encoding\n"
    " - Enables future optimizations (instruction scheduling, peephole optimization)\n"
    " - Matches standard code generation practice in production compilers\n"
).
-spec convert_statement(ast:statement()) -> list(assembly:instruction()).
convert_statement(Statement) ->
    case Statement of
        {return, Expr} ->
            Operand = convert_expression(Expr),
            [{mov, Operand, register}, ret]
    end.

-file("src/codegen.gleam", 50).
?DOC(
    " Convert AST function definition to assembly function definition\n"
    "\n"
    " Function translation strategy:\n"
    " - Preserve function name for linking and debugging\n"
    " - Convert function body (statement) to instruction sequence\n"
    " - Handle function prologue/epilogue through individual instructions\n"
    " - Map high-level function concept to assembly function structure\n"
    "\n"
    " Assembly function structure:\n"
    " - Function name becomes assembly label\n"
    " - Function body becomes list of assembly instructions\n"
    " - Return statement generates mov + ret instruction sequence\n"
    " - Stack management handled by individual instructions, not function wrapper\n"
    "\n"
    " Why this design:\n"
    " - Direct mapping preserves semantic meaning across representations\n"
    " - Function names enable proper linking and symbol resolution\n"
    " - Instruction list format allows flexible code generation patterns\n"
    " - Separates function structure from platform-specific calling conventions\n"
    " - Enables easy extension for multiple statements, parameters, local variables\n"
).
-spec convert_function(ast:function_definition()) -> assembly:function_definition().
convert_function(Func_def) ->
    case Func_def of
        {function, Name, Body} ->
            Instructions = convert_statement(Body),
            {function, Name, Instructions}
    end.

-file("src/codegen.gleam", 24).
?DOC(
    " Main entry point for code generation - transforms AST to assembly representation\n"
    "\n"
    " Code generation philosophy:\n"
    " - Direct translation from high-level AST to low-level assembly instructions\n"
    " - Single-pass generation (no optimization phase in this simple compiler)\n"
    " - Target-independent assembly generation (platform specifics handled in emitter)\n"
    " - Straightforward mapping from language constructs to machine operations\n"
    "\n"
    " Translation strategy:\n"
    " - Program → Assembly: One-to-one mapping of program structure\n"
    " - Functions are preserved as assembly functions with same names\n"
    " - Statements become sequences of assembly instructions\n"
    " - Expressions become operands (immediates, registers, memory references)\n"
    "\n"
    " Why this approach:\n"
    " - Keeps code generation simple and understandable\n"
    " - Separates concerns: codegen creates abstract assembly, emitter handles platform details\n"
    " - Makes debugging easier (clear correspondence between AST and assembly)\n"
    " - Follows standard compiler architecture (AST → IR → Assembly)\n"
    " - Extensible: easy to add more language constructs and assembly patterns\n"
).
-spec generate(ast:program()) -> assembly:assembly().
generate(Program) ->
    case Program of
        {program, Func_def} ->
            {program, convert_function(Func_def)}
    end.
