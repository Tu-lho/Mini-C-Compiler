	.text
	.file	"factor.c"
	.globl	main                            # -- Begin function main
	.p2align	4, 0x90
	.type	main,@function
main:                                   # @main
# %bb.0:                                # %entry
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	movq	8(%rsi), %rdi
	callq	atoi@PLT
	movl	%eax, %ebx
	cmpl	$2, %eax
	jge	.LBB0_1
# %bb.15:                               # %then
	leaq	.Lfmt(%rip), %rdi
	movl	%ebx, %esi
	xorl	%eax, %eax
	callq	printf@PLT
	jmp	.LBB0_14
.LBB0_1:                                # %whilecond.preheader
	cmpl	$4, %ebx
	jae	.LBB0_2
.LBB0_12:                               # %ifcont27
	leaq	.Lfmt.4(%rip), %rdi
	movl	%ebx, %esi
	xorl	%eax, %eax
	callq	printf@PLT
	jmp	.LBB0_13
.LBB0_2:                                # %whilecond6.preheader.preheader
	movl	$2, %ebp
	movl	$1, %r12d
	leaq	.Lfmt.4(%rip), %r14
	jmp	.LBB0_3
	.p2align	4, 0x90
.LBB0_8:                                # %whileend8
                                        #   in Loop: Header=BB0_3 Depth=1
	incl	%ebp
	movl	%ebp, %eax
	imull	%ebp, %eax
	cmpl	%ebx, %eax
	jg	.LBB0_9
.LBB0_3:                                # %whilecond6.preheader
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_16 Depth 2
	movl	%ebx, %eax
	cltd
	idivl	%ebp
	testl	%edx, %edx
	jne	.LBB0_8
# %bb.4:                                # %whilebody7.preheader
                                        #   in Loop: Header=BB0_3 Depth=1
	movl	%eax, %r15d
	cmpl	$1, %r12d
	je	.LBB0_6
# %bb.5:                                # %else13.peel
                                        #   in Loop: Header=BB0_3 Depth=1
	movl	$32, %edi
	callq	putchar@PLT
.LBB0_6:                                # %ifcont15.peel
                                        #   in Loop: Header=BB0_3 Depth=1
	xorl	%r12d, %r12d
	movq	%r14, %rdi
	movl	%ebp, %esi
	xorl	%eax, %eax
	callq	printf@PLT
	movl	%r15d, %eax
	cltd
	idivl	%ebp
	movl	%r15d, %ebx
	testl	%edx, %edx
	jne	.LBB0_8
	.p2align	4, 0x90
.LBB0_16:                               # %ifcont15
                                        #   Parent Loop BB0_3 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	movl	$32, %edi
	callq	putchar@PLT
	xorl	%r12d, %r12d
	movq	%r14, %rdi
	movl	%ebp, %esi
	xorl	%eax, %eax
	callq	printf@PLT
	movl	%ebx, %eax
	cltd
	idivl	%ebp
	movl	%eax, %ebx
	cltd
	idivl	%ebp
	testl	%edx, %edx
	je	.LBB0_16
	jmp	.LBB0_8
.LBB0_9:                                # %whileend
	cmpl	$1, %ebx
	jle	.LBB0_13
# %bb.10:                               # %then22
	cmpl	$1, %r12d
	je	.LBB0_12
# %bb.11:                               # %else25
	movl	$32, %edi
	callq	putchar@PLT
	jmp	.LBB0_12
.LBB0_13:                               # %ifcont31
	movl	$10, %edi
	callq	putchar@PLT
.LBB0_14:                               # %common.ret
	xorl	%eax, %eax
	popq	%rbx
	popq	%r12
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.Lfunc_end0:
	.size	main, .Lfunc_end0-main
                                        # -- End function
	.type	.Lfmt,@object                   # @fmt
	.section	.rodata.str1.1,"aMS",@progbits,1
.Lfmt:
	.asciz	"%d\n"
	.size	.Lfmt, 4

	.type	.Lfmt.4,@object                 # @fmt.4
.Lfmt.4:
	.asciz	"%d"
	.size	.Lfmt.4, 3

	.section	".note.GNU-stack","",@progbits
	.addrsig
