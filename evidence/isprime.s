	.text
	.file	"isprime.c"
	.globl	isPrime                         # -- Begin function isPrime
	.p2align	4, 0x90
	.type	isPrime,@function
isPrime:                                # @isPrime
# %bb.0:                                # %entry
	xorl	%eax, %eax
	cmpl	$1, %edi
	jg	.LBB0_1
.LBB0_11:                               # %common.ret
	retq
.LBB0_1:                                # %ifcont
	cmpl	$2, %edi
	jne	.LBB0_3
# %bb.2:
	movl	$1, %eax
	retq
.LBB0_3:                                # %ifcont5
	testb	$1, %dil
	je	.LBB0_11
# %bb.4:                                # %whilecond.preheader
	cmpl	$9, %edi
	jae	.LBB0_8
# %bb.5:
	movl	$1, %eax
	retq
.LBB0_8:                                # %whilebody.preheader
	movl	$3, %ecx
	.p2align	4, 0x90
.LBB0_9:                                # %whilebody
                                        # =>This Inner Loop Header: Depth=1
	movl	%edi, %eax
	cltd
	idivl	%ecx
	testl	%edx, %edx
	je	.LBB0_10
# %bb.6:                                # %whilecond
                                        #   in Loop: Header=BB0_9 Depth=1
	addl	$2, %ecx
	movl	%ecx, %eax
	imull	%ecx, %eax
	cmpl	%edi, %eax
	jle	.LBB0_9
# %bb.7:
	movl	$1, %eax
	retq
.LBB0_10:
	xorl	%eax, %eax
	retq
.Lfunc_end0:
	.size	isPrime, .Lfunc_end0-isPrime
                                        # -- End function
	.globl	main                            # -- Begin function main
	.p2align	4, 0x90
	.type	main,@function
main:                                   # @main
# %bb.0:                                # %entry
	pushq	%rax
	movq	8(%rsi), %rdi
	callq	atoi@PLT
	leaq	.Lstr(%rip), %rdi
	cmpl	$2, %eax
	jl	.LBB1_10
# %bb.1:                                # %ifcont.i
	leaq	.Lstr.1(%rip), %rsi
	jne	.LBB1_3
.LBB1_9:
	movq	%rsi, %rdi
	jmp	.LBB1_10
.LBB1_3:                                # %ifcont5.i
	movl	%eax, %ecx
	testb	$1, %cl
	jne	.LBB1_4
.LBB1_10:                               # %ifcont
	callq	puts@PLT
	xorl	%eax, %eax
	popq	%rcx
	retq
.LBB1_4:                                # %whilecond.preheader.i
	cmpl	$9, %ecx
	jb	.LBB1_9
# %bb.6:                                # %whilebody.i.preheader
	movl	$5, %r8d
	.p2align	4, 0x90
.LBB1_7:                                # %whilebody.i
                                        # =>This Inner Loop Header: Depth=1
	leal	-2(%r8), %r9d
	movl	%ecx, %eax
	cltd
	idivl	%r9d
	testl	%edx, %edx
	je	.LBB1_10
# %bb.8:                                # %whilecond.i
                                        #   in Loop: Header=BB1_7 Depth=1
	movl	%r8d, %eax
	imull	%r8d, %eax
	addl	$2, %r8d
	cmpl	%ecx, %eax
	jle	.LBB1_7
	jmp	.LBB1_9
.Lfunc_end1:
	.size	main, .Lfunc_end1-main
                                        # -- End function
	.type	.Lstr,@object                   # @str
	.section	.rodata.str1.1,"aMS",@progbits,1
.Lstr:
	.asciz	"false"
	.size	.Lstr, 6

	.type	.Lstr.1,@object                 # @str.1
.Lstr.1:
	.asciz	"true"
	.size	.Lstr.1, 5

	.section	".note.GNU-stack","",@progbits
	.addrsig
