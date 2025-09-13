-module(emitter).
-compile([no_auto_import, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-define(FILEPATH, "src\\emitter.gleam").
-export([emit/3]).

-if(?OTP_RELEASE >= 27).
-define(MODULEDOC(Str), -moduledoc(Str)).
-define(DOC(Str), -doc(Str)).
-else.
-define(MODULEDOC(Str), -compile([])).
-define(DOC(Str), -compile([])).
-endif.

-file("src\\emitter.gleam", 201).
?DOC(
    " Format assembly operand for macOS assembler syntax\n"
    "\n"
    " macOS operand formatting strategy:\n"
    " - Follow AT&T syntax conventions used by Apple's assembler\n"
    " - Use percent prefix for registers (%eax, %ebx, etc.)\n"
    " - Use dollar prefix for immediate values ($42, $100, etc.)\n"
    " - Ensure compatibility with Apple's version of gas assembler\n"
    "\n"
    " Operand types:\n"
    " - Register: %eax (32-bit accumulator register for return values)\n"
    " - Immediate: $value (literal constants embedded in instructions)\n"
    " - Consistent with GNU assembler syntax for cross-platform compatibility\n"
    "\n"
    " Why macOS-specific operand function:\n"
    " - Allows for future platform-specific operand extensions\n"
    " - Enables different register allocation strategies per platform\n"
    " - Maintains clean separation between platform-specific code\n"
    " - Foundation for handling macOS-specific addressing modes\n"
).
-spec show_operand_macos(assembly:operand()) -> binary().
show_operand_macos(Operand) ->
    case Operand of
        register ->
            <<"%eax"/utf8>>;

        {imm, I} ->
            <<"$"/utf8, (gleam@string:inspect(I))/binary>>
    end.

-file("src\\emitter.gleam", 171).
?DOC(
    " Convert abstract assembly instruction to macOS assembler syntax\n"
    "\n"
    " macOS instruction emission strategy:\n"
    " - Use Apple's assembler syntax (based on GNU assembler)\n"
    " - Handle macOS-specific instruction formatting requirements\n"
    " - Generate instructions compatible with Xcode toolchain\n"
    " - Manage stack frame through explicit prologue/epilogue instead of ret\n"
    "\n"
    " Instruction patterns:\n"
    " - MOV: movl source, destination (same AT&T syntax as Linux)\n"
    " - RET: empty string (return handled by epilogue sequence)\n"
    " - Stack management done in function prologue/epilogue, not individual instructions\n"
    "\n"
    " Why macOS-specific function:\n"
    " - Apple's assembler has subtle differences from GNU assembler\n"
    " - Different approach to function return (prologue/epilogue vs individual ret)\n"
    " - Integration with Apple's development toolchain and debugging tools\n"
    " - Handles macOS-specific calling convention requirements\n"
).
-spec emit_instruction_macos(assembly:instruction()) -> binary().
emit_instruction_macos(Instruction) ->
    case Instruction of
        {mov, Src, Dst} ->
            <<<<<<<<"\tmovl "/utf8, (show_operand_macos(Src))/binary>>/binary,
                        ", "/utf8>>/binary,
                    (show_operand_macos(Dst))/binary>>/binary,
                "\n"/utf8>>;

        ret ->
            <<""/utf8>>
    end.

-file("src\\emitter.gleam", 226).
?DOC(
    " Format assembly operand for Linux/GNU assembler syntax\n"
    "\n"
    " Linux operand formatting strategy:\n"
    " - Use standard GNU assembler AT&T syntax conventions\n"
    " - Consistent register naming with percent prefix (%eax, %ebx, etc.)\n"
    " - Standard immediate value formatting with dollar prefix\n"
    " - Compatible with binutils assembler used in Linux distributions\n"
    "\n"
    " Operand types:\n"
    " - Register: %eax (32-bit accumulator, standard for return values in System V ABI)\n"
    " - Immediate: $value (compile-time constants for direct instruction encoding)\n"
    " - Standard AT&T syntax ensures compatibility with gcc toolchain\n"
    "\n"
    " Why separate Linux operand function:\n"
    " - Maintains platform abstraction for potential future differences\n"
    " - Enables platform-specific optimizations and register choices\n"
    " - Clean separation of concerns between platforms\n"
    " - Foundation for supporting different architectures (x86-64, ARM, etc.)\n"
).
-spec show_operand(assembly:operand()) -> binary().
show_operand(Operand) ->
    case Operand of
        register ->
            <<"%eax"/utf8>>;

        {imm, I} ->
            <<"$"/utf8, (gleam@string:inspect(I))/binary>>
    end.

-file("src\\emitter.gleam", 145).
?DOC(
    " Convert abstract assembly instruction to Linux/GNU assembler syntax\n"
    "\n"
    " Linux instruction emission strategy:\n"
    " - Use GNU assembler (gas) AT&T syntax conventions\n"
    " - Include all necessary instruction operands and addressing modes\n"
    " - Generate proper instruction mnemonics for x86-64 architecture\n"
    " - Handle register naming and immediate value formatting\n"
    "\n"
    " Instruction patterns:\n"
    " - MOV: movl source, destination (AT&T syntax: destination last)\n"
    " - RET: ret (simple return instruction, no operands)\n"
    " - Proper tab indentation for assembler formatting conventions\n"
    "\n"
    " Why Linux-specific function:\n"
    " - GNU assembler has specific syntax requirements\n"
    " - AT&T syntax differs from Intel syntax (operand order, prefixes)\n"
    " - Linux toolchain expects specific instruction formatting\n"
    " - Enables integration with gcc/binutils toolchain\n"
).
-spec emit_instruction(assembly:instruction()) -> binary().
emit_instruction(Instruction) ->
    case Instruction of
        {mov, Src, Dst} ->
            <<<<<<<<"\tmovl "/utf8, (show_operand(Src))/binary>>/binary,
                        ", "/utf8>>/binary,
                    (show_operand(Dst))/binary>>/binary,
                "\n"/utf8>>;

        ret ->
            <<"\tret\n"/utf8>>
    end.

-file("src\\emitter.gleam", 252).
?DOC(
    " Generate platform-specific function label names for assembly output\n"
    "\n"
    " Label naming conventions:\n"
    " - Different platforms have different symbol naming requirements\n"
    " - Affects linking, debugging, and symbol resolution\n"
    " - Must match platform C calling conventions for interoperability\n"
    " - Critical for proper function calls and symbol table generation\n"
    "\n"
    " Platform differences:\n"
    " - OSX: Functions prefixed with underscore (_main, _printf, _exit)\n"
    " - Linux: Functions use bare names (main, printf, exit)\n"
    " - Historical difference from early Unix and BSD systems\n"
    "\n"
    " Why this matters:\n"
    " - Incorrect naming breaks linking with C standard library\n"
    " - Debuggers expect platform-standard symbol names\n"
    " - System calls and library functions use platform conventions\n"
    " - Generated code must integrate with existing object files\n"
    " - Standard practice in all C compilers targeting these platforms\n"
).
-spec show_label(binary(), settings:platform()) -> binary().
show_label(Name, Platform) ->
    case Platform of
        o_s_x ->
            <<"_"/utf8, Name/binary>>;

        linux ->
            Name
    end.

-file("src\\emitter.gleam", 283).
?DOC(
    " Generate platform-specific stack security metadata for object files\n"
    "\n"
    " Stack security annotations:\n"
    " - Modern systems require explicit marking of stack execution requirements\n"
    " - Prevents accidental execution of stack data (security measure)\n"
    " - Required by some distributions and security-hardened systems\n"
    " - Part of object file metadata, not executable code\n"
    "\n"
    " Platform requirements:\n"
    " - Linux: GNU stack note marks stack as non-executable (NX bit support)\n"
    " - OSX: No explicit stack note required (handled by linker/loader)\n"
    " - Security feature to prevent stack-based code injection attacks\n"
    "\n"
    " GNU stack note format:\n"
    " - .section .note.GNU-stack,\"\",@progbits creates special ELF section\n"
    " - Empty section indicates stack should not be executable\n"
    " - Linker combines notes from all object files to determine final stack permissions\n"
    " - Standard practice in all GNU/Linux toolchains\n"
    "\n"
    " Why security matters:\n"
    " - Prevents return-oriented programming (ROP) attacks\n"
    " - Enables hardware NX (No eXecute) bit enforcement\n"
    " - Required for modern Linux distributions and security policies\n"
    " - Standard practice in production compilers and system software\n"
).
-spec emit_stack_note(settings:platform()) -> binary().
emit_stack_note(Platform) ->
    case Platform of
        o_s_x ->
            <<""/utf8>>;

        linux ->
            <<"\t.section .note.GNU-stack,\"\",@progbits\n"/utf8>>
    end.

-file("src\\emitter.gleam", 91).
?DOC(
    " Convert function definition to platform-specific assembly text\n"
    "\n"
    " Platform-specific assembly generation strategy:\n"
    " - Handle major differences between OSX (macOS) and Linux assembly syntax\n"
    " - Generate proper assembler directives for each platform's toolchain\n"
    " - Include necessary metadata for linking and debugging\n"
    " - Follow platform calling conventions and ABI requirements\n"
    "\n"
    " OSX (macOS) assembly characteristics:\n"
    " - Mach-O object format with specific section directives\n"
    " - Function names prefixed with underscore (_main vs main)\n"
    " - Specific text section: __TEXT,__text with alignment directives\n"
    " - Stack frame management with explicit prologue/epilogue\n"
    " - Subsections_via_symbols directive for linker optimization\n"
    "\n"
    " Linux assembly characteristics:\n"
    " - ELF object format with GNU assembler syntax\n"
    " - Standard function names without prefix\n"
    " - Simple .globl directive for symbol export\n"
    " - GNU stack note for non-executable stack marking\n"
    " - More minimal assembly structure\n"
    "\n"
    " Why platform-specific emission:\n"
    " - Assembly syntax varies significantly between platforms\n"
    " - Object file formats require different metadata and directives\n"
    " - Calling conventions and ABI differ between systems\n"
    " - Integrates with platform-standard toolchains and linkers\n"
    " - Enables proper debugging symbol generation\n"
).
-spec emit_assembly(assembly:function_definition(), settings:platform()) -> binary().
emit_assembly(Func_def, Platform) ->
    case Func_def of
        {function, Name, Instructions} ->
            Label = show_label(Name, Platform),
            case Platform of
                o_s_x ->
                    Header = <<<<<<<<"\t.section\t__TEXT,__text,regular,pure_instructions\n\t.globl\t"/utf8,
                                    Label/binary>>/binary,
                                "\n\t.p2align\t4, 0x90\n"/utf8>>/binary,
                            Label/binary>>/binary,
                        ":\n"/utf8>>,
                    Prologue = <<"\tpushq\t%rbp\n\tmovq\t%rsp, %rbp\n"/utf8>>,
                    Body = gleam@string:join(
                        gleam@list:map(
                            Instructions,
                            fun(Inst) -> emit_instruction_macos(Inst) end
                        ),
                        <<""/utf8>>
                    ),
                    Epilogue = <<"\tpopq\t%rbp\n\tretq\n"/utf8>>,
                    Footer = <<".subsections_via_symbols\n"/utf8>>,
                    <<<<<<<<Header/binary, Prologue/binary>>/binary,
                                Body/binary>>/binary,
                            Epilogue/binary>>/binary,
                        Footer/binary>>;

                linux ->
                    Header@1 = <<<<<<<<"\n  .globl "/utf8, Label/binary>>/binary,
                                "\n"/utf8>>/binary,
                            Label/binary>>/binary,
                        ":\n"/utf8>>,
                    Body@1 = gleam@string:join(
                        gleam@list:map(Instructions, fun emit_instruction/1),
                        <<""/utf8>>
                    ),
                    Stack_note = emit_stack_note(Platform),
                    <<<<Header@1/binary, Body@1/binary>>/binary,
                        Stack_note/binary>>
            end
    end.

-file("src\\emitter.gleam", 47).
?DOC(
    " Assembly emission module - converts abstract assembly to platform-specific text format\n"
    "\n"
    " Assembly emission responsibilities:\n"
    " - Transform abstract assembly instructions into concrete assembler syntax\n"
    " - Handle platform-specific assembler directives and calling conventions\n"
    " - Generate proper object file metadata (sections, symbols, stack notes)\n"
    " - Emit human-readable assembly that can be assembled by system tools (gas, nasm)\n"
    "\n"
    " Platform abstraction strategy:\n"
    " - Abstract assembly from codegen is platform-independent\n"
    " - Emitter handles all platform-specific syntax and ABI differences\n"
    " - Separate emission functions for different platforms enable clean specialization\n"
    " - Generated assembly integrates with standard toolchains (gcc, clang, ld)\n"
    "\n"
    " Why text-based assembly output:\n"
    " - Integrates with existing assembler tools rather than generating object files directly\n"
    " - Easier debugging: developers can inspect generated assembly code\n"
    " - Leverages mature assembler implementations for optimization and error checking\n"
    " - Standard practice in production compilers (gcc, clang emit assembly first)\n"
    " - Enables manual assembly optimization and inspection during development\n"
    " Main assembly emission entry point - converts abstract assembly to platform-specific file\n"
    "\n"
    " Assembly file generation strategy:\n"
    " - Transform abstract assembly representation into concrete assembler syntax\n"
    " - Handle platform-specific differences in one centralized location\n"
    " - Generate assembly file that can be processed by system assembler (gas, nasm)\n"
    " - Provide clear error messages for file I/O failures\n"
    "\n"
    " File output approach:\n"
    " - Write complete assembly program as single text file\n"
    " - Use platform-appropriate file extension (.s) and format\n"
    " - Generate self-contained assembly that includes all necessary metadata\n"
    " - Integration point with external assembler toolchain\n"
    "\n"
    " Why this design:\n"
    " - Single responsibility: only handles assembly-to-text conversion\n"
    " - Platform abstraction: all platform differences handled in emit_assembly\n"
    " - Error handling: file I/O failures are explicitly handled and reported\n"
    " - Standard practice: matches gcc/clang assembly emission approach\n"
    " - Debugging friendly: generated assembly files can be manually inspected\n"
).
-spec emit(binary(), assembly:assembly(), settings:platform()) -> {ok, nil} |
    {error, binary()}.
emit(Assembly_file, Asm, Platform) ->
    case Asm of
        {program, Func_def} ->
            Content = emit_assembly(Func_def, Platform),
            case simplifile:write(Assembly_file, Content) of
                {ok, nil} ->
                    {ok, nil};

                {error, _} ->
                    {error, <<"Failed to write assembly file"/utf8>>}
            end
    end.
