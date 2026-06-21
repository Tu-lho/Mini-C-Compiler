	.text
	.file	"pidigits.c"
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0                          # -- Begin function main
.LCPI0_0:
	.long	2                               # 0x2
	.long	2                               # 0x2
	.long	2                               # 0x2
	.long	2                               # 0x2
	.text
	.globl	main
	.p2align	4, 0x90
	.type	main,@function
main:                                   # @main
# %bb.0:                                # %entry
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$20024, %rsp                    # imm = 0x4E38
	movq	8(%rsi), %rdi
	callq	atoi@PLT
	testl	%eax, %eax
	jle	.LBB0_28
# %bb.1:                                # %ifcont
	movl	%eax, %ebx
	leal	(%rbx,%rbx), %eax
	leal	(%rax,%rax,4), %ebp
	movslq	%ebp, %rcx
	imulq	$1431655766, %rcx, %rax         # imm = 0x55555556
	movq	%rax, %rdx
	shrq	$63, %rdx
	shrq	$32, %rax
	addl	%edx, %eax
	cmpl	$-2, %ecx
	jl	.LBB0_8
# %bb.2:                                # %whilebody.preheader
	leal	1(%rax), %ecx
	cmpl	$8, %ecx
	jae	.LBB0_5
# %bb.3:
	xorl	%edx, %edx
	jmp	.LBB0_4
.LBB0_5:                                # %vector.ph
	movl	%ecx, %edx
	andl	$-8, %edx
	leaq	(,%rcx,4), %rsi
	andq	$-32, %rsi
	xorl	%edi, %edi
	movaps	.LCPI0_0(%rip), %xmm0           # xmm0 = [2,2,2,2]
	.p2align	4, 0x90
.LBB0_6:                                # %vector.body
                                        # =>This Inner Loop Header: Depth=1
	movups	%xmm0, 24(%rsp,%rdi)
	movups	%xmm0, 40(%rsp,%rdi)
	addq	$32, %rdi
	cmpq	%rdi, %rsi
	jne	.LBB0_6
# %bb.7:                                # %middle.block
	cmpq	%rcx, %rdx
	je	.LBB0_8
	.p2align	4, 0x90
.LBB0_4:                                # %whilebody
                                        # =>This Inner Loop Header: Depth=1
	movl	$2, 24(%rsp,%rdx,4)
	incq	%rdx
	cmpq	%rdx, %rcx
	jne	.LBB0_4
.LBB0_8:                                # %whilecond13.preheader.lr.ph
	movl	%eax, %ecx
	cmpl	$2, %ebx
	movl	$1, %r13d
	cmovll	%r13d, %ebx
	incq	%rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	leal	1(,%rax,2), %eax
	movl	%eax, 12(%rsp)                  # 4-byte Spill
	xorl	%r12d, %r12d
	xorl	%esi, %esi
	xorl	%r14d, %r14d
	jmp	.LBB0_9
	.p2align	4, 0x90
.LBB0_13:                               # %then32
                                        #   in Loop: Header=BB0_9 Depth=1
	incl	%r12d
	movl	%r12d, %r15d
.LBB0_26:                               # %ifcont59
                                        #   in Loop: Header=BB0_9 Depth=1
	incl	%r14d
	movl	%r15d, %r12d
	cmpl	%ebx, %r14d
	je	.LBB0_27
.LBB0_9:                                # %whilecond13.preheader
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_11 Depth 2
                                        #     Child Loop BB0_24 Depth 2
                                        #     Child Loop BB0_17 Depth 2
	cmpl	$-2, %ebp
	jl	.LBB0_19
# %bb.10:                               # %whilebody14.preheader
                                        #   in Loop: Header=BB0_9 Depth=1
	xorl	%eax, %eax
	movl	12(%rsp), %ecx                  # 4-byte Reload
	movq	16(%rsp), %rdi                  # 8-byte Reload
	.p2align	4, 0x90
.LBB0_11:                               # %whilebody14
                                        #   Parent Loop BB0_9 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	movl	20(%rsp,%rdi,4), %edx
	leal	(%rdx,%rdx,4), %edx
	imull	%edi, %eax
	leal	(%rax,%rdx,2), %eax
	cltd
	idivl	%ecx
	movl	%edx, 20(%rsp,%rdi,4)
	addl	$-2, %ecx
                                        # kill: def $eax killed $eax def $rax
	decq	%rdi
	jg	.LBB0_11
# %bb.12:                               # %whileend15
                                        #   in Loop: Header=BB0_9 Depth=1
	movslq	%eax, %rcx
	imulq	$1717986919, %rcx, %r15         # imm = 0x66666667
	movq	%r15, %rcx
	shrq	$63, %rcx
	sarq	$34, %r15
	addl	%ecx, %r15d
	leal	(%r15,%r15), %ecx
	leal	(%rcx,%rcx,4), %ecx
	movl	%eax, %edx
	subl	%ecx, %edx
	movl	%edx, 24(%rsp)
	leal	-90(%rax), %ecx
	cmpl	$9, %ecx
	jbe	.LBB0_13
# %bb.14:                               # %else34
                                        #   in Loop: Header=BB0_9 Depth=1
	addl	$-100, %eax
	cmpl	$9, %eax
	ja	.LBB0_20
# %bb.15:                               # %then36
                                        #   in Loop: Header=BB0_9 Depth=1
	incl	%esi
	xorl	%r15d, %r15d
	testl	%r12d, %r12d
	jle	.LBB0_26
# %bb.16:                               # %whilebody39.preheader
                                        #   in Loop: Header=BB0_9 Depth=1
	movl	%esi, 8(%rsp)                   # 4-byte Spill
	incl	%r12d
	.p2align	4, 0x90
.LBB0_17:                               # %whilebody39
                                        #   Parent Loop BB0_9 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	movl	$48, %edi
	callq	putchar@PLT
	decl	%r12d
	cmpl	$1, %r12d
	ja	.LBB0_17
# %bb.18:                               #   in Loop: Header=BB0_9 Depth=1
	movl	8(%rsp), %esi                   # 4-byte Reload
	jmp	.LBB0_26
	.p2align	4, 0x90
.LBB0_19:                               # %else34.thread
                                        #   in Loop: Header=BB0_9 Depth=1
	movl	$0, 24(%rsp)
	xorl	%r15d, %r15d
.LBB0_20:                               # %else44
                                        #   in Loop: Header=BB0_9 Depth=1
	cmpl	$1, %r13d
	je	.LBB0_22
# %bb.21:                               # %else47
                                        #   in Loop: Header=BB0_9 Depth=1
	leaq	.Lfmt.4(%rip), %rdi
	xorl	%eax, %eax
	callq	printf@PLT
.LBB0_22:                               # %ifcont50
                                        #   in Loop: Header=BB0_9 Depth=1
	xorl	%r13d, %r13d
	testl	%r12d, %r12d
	jle	.LBB0_25
# %bb.23:                               # %whilebody52.preheader
                                        #   in Loop: Header=BB0_9 Depth=1
	incl	%r12d
	.p2align	4, 0x90
.LBB0_24:                               # %whilebody52
                                        #   Parent Loop BB0_9 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	movl	$57, %edi
	callq	putchar@PLT
	decl	%r12d
	cmpl	$1, %r12d
	ja	.LBB0_24
.LBB0_25:                               #   in Loop: Header=BB0_9 Depth=1
	movl	%r15d, %esi
	xorl	%r15d, %r15d
	jmp	.LBB0_26
.LBB0_27:                               # %whileend9
	leaq	.Lfmt.4(%rip), %rdi
	xorl	%eax, %eax
	callq	printf@PLT
.LBB0_28:                               # %common.ret
	movl	$10, %edi
	callq	putchar@PLT
	xorl	%eax, %eax
	addq	$20024, %rsp                    # imm = 0x4E38
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.Lfunc_end0:
	.size	main, .Lfunc_end0-main
                                        # -- End function
	.type	.Lfmt.4,@object                 # @fmt.4
	.section	.rodata.str1.1,"aMS",@progbits,1
.Lfmt.4:
	.asciz	"%d"
	.size	.Lfmt.4, 3

	.section	".note.GNU-stack","",@progbits
	.addrsig
