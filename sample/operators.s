	.section	__TEXT,__text,regular,pure_instructions
	.globl	_unary_mix
	.p2align	4, 0x90
_unary_mix:
	pushq	%rbp
	movq	%rsp, %rbp
	movl $-6, %eax
	popq	%rbp
	retq
.subsections_via_symbols
