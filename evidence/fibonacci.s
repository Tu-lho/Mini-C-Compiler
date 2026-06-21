	.text
	.file	"fibonacci.c"
	.globl	fibonacci                       # -- Begin function fibonacci
	.p2align	4, 0x90
	.type	fibonacci,@function
fibonacci:                              # @fibonacci
# %bb.0:                                # %entry
	testl	%edi, %edi
	jle	.LBB0_1
# %bb.3:                                # %ifcont
	movl	$1, %eax
	cmpl	$1, %edi
	je	.LBB0_2
# %bb.4:                                # %whilebody.preheader
	movl	$1, %ecx
	xorl	%esi, %esi
	movl	$2, %edx
	.p2align	4, 0x90
.LBB0_5:                                # %whilebody
                                        # =>This Inner Loop Header: Depth=1
	movl	%esi, %eax
	addl	%ecx, %eax
	incl	%edx
	movl	%ecx, %esi
	movl	%eax, %ecx
	cmpl	%edi, %edx
	jle	.LBB0_5
.LBB0_2:                                # %common.ret
	retq
.LBB0_1:
	xorl	%eax, %eax
	retq
.Lfunc_end0:
	.size	fibonacci, .Lfunc_end0-fibonacci
                                        # -- End function
	.globl	main                            # -- Begin function main
	.p2align	4, 0x90
	.type	main,@function
main:                                   # @main
# %bb.0:                                # %entry
	pushq	%rax
	movq	8(%rsi), %rdi
	callq	atoi@PLT
	testl	%eax, %eax
	jle	.LBB1_1
# %bb.2:                                # %ifcont.i
	movl	$1, %esi
	cmpl	$1, %eax
	je	.LBB1_5
# %bb.3:                                # %whilebody.i.preheader
	movl	$1, %ecx
	xorl	%edi, %edi
	movl	$2, %edx
	.p2align	4, 0x90
.LBB1_4:                                # %whilebody.i
                                        # =>This Inner Loop Header: Depth=1
	movl	%edi, %esi
	addl	%ecx, %esi
	incl	%edx
	movl	%ecx, %edi
	movl	%esi, %ecx
	cmpl	%eax, %edx
	jle	.LBB1_4
	jmp	.LBB1_5
.LBB1_1:
	xorl	%esi, %esi
.LBB1_5:                                # %fibonacci.exit
	leaq	.Lfmt(%rip), %rdi
	xorl	%eax, %eax
	callq	printf@PLT
	xorl	%eax, %eax
	popq	%rcx
	retq
.Lfunc_end1:
	.size	main, .Lfunc_end1-main
                                        # -- End function
	.type	.Lfmt,@object                   # @fmt
	.section	.rodata.str1.1,"aMS",@progbits,1
.Lfmt:
	.asciz	"%d\n"
	.size	.Lfmt, 4

	.section	".note.GNU-stack","",@progbits
	.addrsig
