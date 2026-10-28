
work/root-analysis/gb202/dell-pro6000-98.02.8d/RTXPRO6000_98.02.8D.00.01_FW_upgrade.bin:	file format elf64-x86-64

Disassembly of section .text:

0000000000405000 <.text>:
  81b900:      	<unknown>
  81b901:      	movabsq	$0x3fffffffffffffff, %r15 # imm = 0x3FFFFFFFFFFFFFFF
  81b90b:      	jmp	0x81b866 <.text+0x416866>
  81b910:      	pushq	%rbx
  81b911:      	movq	%rdi, %rbx
  81b914:      	leaq	0x10(%rdi), %rax
  81b918:      	movq	%rax, (%rdi)
  81b91b:      	subq	$0x8, %rsp
  81b91f:      	pushq	$0x0
  81b921:      	movl	$0xd4b648, %edx         # imm = 0xD4B648
  81b926:      	movl	$0xd4b640, %esi         # imm = 0xD4B640
  81b92b:      	callq	0x40eb78 <.text+0x9b78>
  81b930:      	addq	$0x10, %rsp
  81b934:      	movq	%rbx, %rax
  81b937:      	popq	%rbx
  81b938:      	retq
  81b939:      	nop
  81b93a:      	pushq	%rbx
  81b93b:      	movq	%rdi, %rbx
  81b93e:      	leaq	0x10(%rdi), %rax
  81b942:      	movq	%rax, (%rdi)
  81b945:      	subq	$0x8, %rsp
  81b949:      	pushq	$0x0
  81b94b:      	movl	$0xd4b654, %edx         # imm = 0xD4B654
  81b950:      	movl	$0xd4b649, %esi         # imm = 0xD4B649
  81b955:      	callq	0x40eb78 <.text+0x9b78>
  81b95a:      	addq	$0x10, %rsp
  81b95e:      	movq	%rbx, %rax
  81b961:      	popq	%rbx
  81b962:      	retq
  81b963:      	nop
  81b964:      	pushq	%rbp
  81b965:      	pushq	%rbx
  81b966:      	subq	$0x28, %rsp
  81b96a:      	callq	0x64309e <.text+0x23e09e>
  81b96f:      	movq	%rax, %rbx
  81b972:      	movq	(%rax), %rax
  81b975:      	movq	0x78(%rax), %rbp
  81b979:      	leaq	0x10(%rsp), %rax
  81b97e:      	movq	%rax, (%rsp)
  81b982:      	subq	$0x8, %rsp
  81b986:      	pushq	$0x0
  81b988:      	movl	$0xd4b75a, %edx         # imm = 0xD4B75A
  81b98d:      	movl	$0xd4b658, %esi         # imm = 0xD4B658
  81b992:      	leaq	0x10(%rsp), %rdi
  81b997:      	callq	0x40eb78 <.text+0x9b78>
  81b99c:      	addq	$0x10, %rsp
  81b9a0:      	movq	%rsp, %rsi
  81b9a3:      	movq	%rbx, %rdi
  81b9a6:      	callq	*%rbp
  81b9a8:      	movq	(%rsp), %rdi
  81b9ac:      	leaq	0x10(%rsp), %rax
  81b9b1:      	cmpq	%rax, %rdi
  81b9b4:      	je	0x81b9bb <.text+0x4169bb>
  81b9b6:      	callq	0xbe8220 <.text+0x7e3220>
  81b9bb:      	addq	$0x28, %rsp
  81b9bf:      	popq	%rbx
  81b9c0:      	popq	%rbp
  81b9c1:      	retq
  81b9c2:      	movq	%rax, %rbx
  81b9c5:      	movq	(%rsp), %rdi
  81b9c9:      	leaq	0x10(%rsp), %rax
  81b9ce:      	cmpq	%rax, %rdi
  81b9d1:      	je	0x81b9d8 <.text+0x4169d8>
  81b9d3:      	callq	0xbe8220 <.text+0x7e3220>
  81b9d8:      	movq	%rbx, %rdi
  81b9db:      	callq	0xc86e00 <.text+0x881e00>
  81b9e0:      	pushq	%r14
  81b9e2:      	pushq	%r13
  81b9e4:      	pushq	%r12
  81b9e6:      	pushq	%rbp
  81b9e7:      	pushq	%rbx
  81b9e8:      	subq	$0x40, %rsp
  81b9ec:      	movq	%rdi, %rbx
  81b9ef:      	movq	%rsi, %r14
  81b9f2:      	movq	$-0x1, %rdx
  81b9f9:      	movl	$0x2e, %esi
  81b9fe:      	callq	0xc3ff20 <.text+0x83af20>
  81ba03:      	cmpq	$-0x1, %rax
  81ba07:      	je	0x81bb91 <.text+0x416b91>
  81ba0d:      	movq	0x8(%rbx), %rdx
  81ba11:      	cmpq	%rdx, %rax
  81ba14:      	ja	0x81baf3 <.text+0x416af3>
  81ba1a:      	leaq	0x10(%rsp), %rcx
  81ba1f:      	movq	%rcx, (%rsp)
  81ba23:      	movq	(%rbx), %rsi
  81ba26:      	addq	%rsi, %rdx
  81ba29:      	addq	%rax, %rsi
  81ba2c:      	subq	$0x8, %rsp
  81ba30:      	pushq	$0x0
  81ba32:      	leaq	0x10(%rsp), %rdi
  81ba37:      	callq	0x40eb78 <.text+0x9b78>
  81ba3c:      	leaq	0x40(%rsp), %rax
  81ba41:      	movq	%rax, 0x30(%rsp)
  81ba46:      	movq	$0x0, 0x38(%rsp)
  81ba4f:      	movb	$0x0, 0x40(%rsp)
  81ba54:      	addq	$0x10, %rsp
  81ba58:      	cmpq	$0x0, 0x8(%rsp)
  81ba5e:      	je	0x81bbd7 <.text+0x416bd7>
  81ba64:      	movq	(%rsp), %rax
  81ba68:      	movsbl	(%rax), %edi
  81ba6b:      	callq	0x404a50 <tolower@plt>
  81ba70:      	movl	%eax, %ebp
  81ba72:      	movl	$0x0, %ebx
  81ba77:      	movl	$0x1, %r12d
  81ba7d:      	movl	$0x0, %r13d
  81ba83:      	movq	0x20(%rsp), %rax
  81ba88:      	movb	%bpl, (%rax,%r13)
  81ba8c:      	movq	%r12, 0x28(%rsp)
  81ba91:      	movq	0x20(%rsp), %rax
  81ba96:      	movb	$0x0, (%rax,%r12)
  81ba9b:      	addq	$0x1, %rbx
  81ba9f:      	cmpq	0x8(%rsp), %rbx
  81baa4:      	jae	0x81bb14 <.text+0x416b14>
  81baa6:      	movq	(%rsp), %rax
  81baaa:      	movsbl	(%rax,%rbx), %edi
  81baae:      	callq	0x404a50 <tolower@plt>
  81bab3:      	movl	%eax, %ebp
  81bab5:      	movq	0x28(%rsp), %r13
  81baba:      	leaq	0x1(%r13), %r12
  81babe:      	leaq	0x30(%rsp), %rax
  81bac3:      	cmpq	%rax, 0x20(%rsp)
  81bac8:      	je	0x81bb0d <.text+0x416b0d>
  81baca:      	movq	0x30(%rsp), %rax
  81bacf:      	cmpq	%rax, %r12
  81bad2:      	jbe	0x81ba83 <.text+0x416a83>
  81bad4:      	movl	$0x1, %r8d
  81bada:      	movl	$0x0, %ecx
  81badf:      	movl	$0x0, %edx
  81bae4:      	movq	%r13, %rsi
  81bae7:      	leaq	0x20(%rsp), %rdi
  81baec:      	callq	0xc3e390 <.text+0x839390>
  81baf1:      	jmp	0x81ba83 <.text+0x416a83>
  81baf3:      	movq	%rdx, %rcx
  81baf6:      	movq	%rax, %rdx
  81baf9:      	movl	$0xc95248, %esi         # imm = 0xC95248
  81bafe:      	movl	$0xc911a0, %edi         # imm = 0xC911A0
  81bb03:      	movl	$0x0, %eax
  81bb08:      	callq	0xc34d00 <.text+0x82fd00>
  81bb0d:      	movl	$0xf, %eax
  81bb12:      	jmp	0x81bacf <.text+0x416acf>
  81bb14:      	movq	0x28(%rsp), %rbx
  81bb19:      	movq	0x8(%r14), %rbp
  81bb1d:      	cmpq	%rbp, %rbx
  81bb20:      	movq	%rbp, %rdx
  81bb23:      	cmovbeq	%rbx, %rdx
  81bb27:      	movq	0x20(%rsp), %r12
  81bb2c:      	testq	%rdx, %rdx
  81bb2f:      	je	0x81bb42 <.text+0x416b42>
  81bb31:      	movq	(%r14), %rsi
  81bb34:      	movq	%r12, %rdi
  81bb37:      	callq	0x4042d0 <memcmp@plt>
  81bb3c:      	movl	%eax, %edx
  81bb3e:      	testl	%eax, %eax
  81bb40:      	jne	0x81bb64 <.text+0x416b64>
  81bb42:      	subq	%rbp, %rbx
  81bb45:      	movq	%rbx, %rax
  81bb48:      	movl	$0x7fffffff, %edx       # imm = 0x7FFFFFFF
  81bb4d:      	cmpq	$0x7fffffff, %rbx       # imm = 0x7FFFFFFF
  81bb54:      	jg	0x81bb64 <.text+0x416b64>
  81bb56:      	cmpq	$-0x80000000, %rax      # imm = 0x80000000
  81bb5c:      	movl	$0x80000000, %edx       # imm = 0x80000000
  81bb61:      	cmovgel	%ebx, %edx
  81bb64:      	testl	%edx, %edx
  81bb66:      	sete	%bpl
  81bb6a:      	leaq	0x30(%rsp), %rax
  81bb6f:      	cmpq	%rax, %r12
  81bb72:      	je	0x81bb7c <.text+0x416b7c>
  81bb74:      	movq	%r12, %rdi
  81bb77:      	callq	0xbe8220 <.text+0x7e3220>
  81bb7c:      	movq	(%rsp), %rdi
  81bb80:      	leaq	0x10(%rsp), %rax
  81bb85:      	cmpq	%rax, %rdi
  81bb88:      	je	0x81bb96 <.text+0x416b96>
  81bb8a:      	callq	0xbe8220 <.text+0x7e3220>
  81bb8f:      	jmp	0x81bb96 <.text+0x416b96>
  81bb91:      	movl	$0x0, %ebp
  81bb96:      	movl	%ebp, %eax
  81bb98:      	addq	$0x40, %rsp
  81bb9c:      	popq	%rbx
  81bb9d:      	popq	%rbp
  81bb9e:      	popq	%r12
  81bba0:      	popq	%r13
  81bba2:      	popq	%r14
  81bba4:      	retq
  81bba5:      	movq	%rax, %rbx
  81bba8:      	movq	0x20(%rsp), %rdi
  81bbad:      	leaq	0x30(%rsp), %rax
  81bbb2:      	cmpq	%rax, %rdi
  81bbb5:      	je	0x81bbbc <.text+0x416bbc>
  81bbb7:      	callq	0xbe8220 <.text+0x7e3220>
  81bbbc:      	movq	(%rsp), %rdi
  81bbc0:      	leaq	0x10(%rsp), %rax
  81bbc5:      	cmpq	%rax, %rdi
  81bbc8:      	je	0x81bbcf <.text+0x416bcf>
  81bbca:      	callq	0xbe8220 <.text+0x7e3220>
  81bbcf:      	movq	%rbx, %rdi
  81bbd2:      	callq	0xc86e00 <.text+0x881e00>
  81bbd7:      	movq	0x8(%r14), %rbx
  81bbdb:      	negq	%rbx
  81bbde:      	movq	%rbx, %rax
  81bbe1:      	movl	$0x0, %ebp
  81bbe6:      	leaq	0x30(%rsp), %r12
  81bbeb:      	cmpq	$0x7fffffff, %rbx       # imm = 0x7FFFFFFF
  81bbf2:      	jle	0x81bb56 <.text+0x416b56>
  81bbf8:      	jmp	0x81bb7c <.text+0x416b7c>
  81bbfa:      	pushq	%rbp
  81bbfb:      	pushq	%rbx
  81bbfc:      	subq	$0x28, %rsp
  81bc00:      	callq	0x42cc6c <.text+0x27c6c>
  81bc05:      	movq	(%rax), %rdx
  81bc08:      	movq	%rax, %rdi
  81bc0b:      	callq	*0x148(%rdx)
  81bc11:      	callq	0x64309e <.text+0x23e09e>
  81bc16:      	movq	%rax, %rbx
  81bc19:      	movq	(%rax), %rax
  81bc1c:      	movq	0x78(%rax), %rbp
  81bc20:      	leaq	0x10(%rsp), %rax
  81bc25:      	movq	%rax, (%rsp)
  81bc29:      	subq	$0x8, %rsp
  81bc2d:      	pushq	$0x0
  81bc2f:      	movl	$0xd4b780, %edx         # imm = 0xD4B780
  81bc34:      	movl	$0xd4b760, %esi         # imm = 0xD4B760
  81bc39:      	leaq	0x10(%rsp), %rdi
  81bc3e:      	callq	0x40eb78 <.text+0x9b78>
  81bc43:      	addq	$0x10, %rsp
  81bc47:      	movq	%rsp, %rsi
  81bc4a:      	movq	%rbx, %rdi
  81bc4d:      	callq	*%rbp
  81bc4f:      	movq	(%rsp), %rdi
  81bc53:      	leaq	0x10(%rsp), %rax
  81bc58:      	cmpq	%rax, %rdi
  81bc5b:      	je	0x81bc62 <.text+0x416c62>
  81bc5d:      	callq	0xbe8220 <.text+0x7e3220>
  81bc62:      	addq	$0x28, %rsp
  81bc66:      	popq	%rbx
  81bc67:      	popq	%rbp
  81bc68:      	retq
  81bc69:      	movq	%rax, %rbx
  81bc6c:      	movq	(%rsp), %rdi
  81bc70:      	leaq	0x10(%rsp), %rax
  81bc75:      	cmpq	%rax, %rdi
  81bc78:      	je	0x81bc7f <.text+0x416c7f>
  81bc7a:      	callq	0xbe8220 <.text+0x7e3220>
  81bc7f:      	movq	%rbx, %rdi
  81bc82:      	callq	0xc86e00 <.text+0x881e00>
  81bc87:      	nop
  81bc88:      	pushq	%rbp
  81bc89:      	pushq	%rbx
  81bc8a:      	subq	$0x28, %rsp
  81bc8e:      	movq	(%rdi), %rax
  81bc91:      	callq	*0x140(%rax)
  81bc97:      	callq	0x5549d6 <.text+0x14f9d6>
  81bc9c:      	movq	%rax, %rbx
  81bc9f:      	movq	(%rax), %rax
  81bca2:      	movq	0x28(%rax), %rbp
  81bca6:      	leaq	0x10(%rsp), %rax
  81bcab:      	movq	%rax, (%rsp)
  81bcaf:      	subq	$0x8, %rsp
  81bcb3:      	pushq	$0x0
  81bcb5:      	movl	$0xd4c13e, %edx         # imm = 0xD4C13E
  81bcba:      	movl	$0xd4c137, %esi         # imm = 0xD4C137
  81bcbf:      	leaq	0x10(%rsp), %rdi
  81bcc4:      	callq	0x40eb78 <.text+0x9b78>
  81bcc9:      	addq	$0x10, %rsp
  81bccd:      	movq	%rsp, %rsi
  81bcd0:      	movq	%rbx, %rdi
  81bcd3:      	callq	*%rbp
  81bcd5:      	movl	%eax, %ebx
  81bcd7:      	movq	(%rsp), %rdi
  81bcdb:      	leaq	0x10(%rsp), %rax
  81bce0:      	cmpq	%rax, %rdi
  81bce3:      	je	0x81bcea <.text+0x416cea>
  81bce5:      	callq	0xbe8220 <.text+0x7e3220>
  81bcea:      	cmpb	$0x1, %bl
  81bced:      	sbbl	%eax, %eax
  81bcef:      	andl	$0x5, %eax
  81bcf2:      	addq	$0x28, %rsp
  81bcf6:      	popq	%rbx
  81bcf7:      	popq	%rbp
  81bcf8:      	retq
  81bcf9:      	movq	%rax, %rbx
  81bcfc:      	movq	(%rsp), %rdi
  81bd00:      	leaq	0x10(%rsp), %rax
  81bd05:      	cmpq	%rax, %rdi
  81bd08:      	je	0x81bd0f <.text+0x416d0f>
  81bd0a:      	callq	0xbe8220 <.text+0x7e3220>
  81bd0f:      	movq	%rbx, %rdi
  81bd12:      	callq	0xc86e00 <.text+0x881e00>
  81bd17:      	nop
  81bd18:      	pushq	%r13
  81bd1a:      	pushq	%r12
  81bd1c:      	pushq	%rbp
  81bd1d:      	pushq	%rbx
  81bd1e:      	subq	$0x10, %rsp
  81bd22:      	movq	%rdi, %rbx
  81bd25:      	movl	%edx, %r12d
  81bd28:      	leaq	0x10(%rdi), %r13
  81bd2c:      	movq	%r13, (%rdi)
  81bd2f:      	pushq	$0x0
  81bd31:      	movl	$0xd2e98c, %edx         # imm = 0xD2E98C
  81bd36:      	movl	$0xd2e988, %esi         # imm = 0xD2E988
  81bd3b:      	callq	0x40eb78 <.text+0x9b78>
  81bd40:      	addq	$0x10, %rsp
  81bd44:      	cmpb	$0xe, %r12b
  81bd48:      	ja	0x81be0a <.text+0x416e0a>
  81bd4e:      	movzbl	%r12b, %ebp
  81bd52:      	jmpq	*0xd4b790(,%rbp,8)
  81bd59:      	movq	0x8(%rbx), %rdx
  81bd5d:      	movl	$0x8, %r8d
  81bd63:      	movl	$0xd4b781, %ecx         # imm = 0xD4B781
  81bd68:      	movl	$0x0, %esi
  81bd6d:      	movq	%rbx, %rdi
  81bd70:      	callq	0xc3ef80 <.text+0x839f80>
  81bd75:      	jmp	0x81be0a <.text+0x416e0a>
  81bd7a:      	movq	0x8(%rbx), %rdx
  81bd7e:      	movl	$0x5, %r8d
  81bd84:      	movl	$0xcf4e67, %ecx         # imm = 0xCF4E67
  81bd89:      	movl	$0x0, %esi
  81bd8e:      	movq	%rbx, %rdi
  81bd91:      	callq	0xc3ef80 <.text+0x839f80>
  81bd96:      	jmp	0x81be0a <.text+0x416e0a>
  81bd98:      	movq	0x8(%rbx), %rdx
  81bd9c:      	movl	$0x4, %r8d
  81bda2:      	movl	$0xd4b78a, %ecx         # imm = 0xD4B78A
  81bda7:      	movl	$0x0, %esi
  81bdac:      	movq	%rbx, %rdi
  81bdaf:      	callq	0xc3ef80 <.text+0x839f80>
  81bdb4:      	jmp	0x81be0a <.text+0x416e0a>
  81bdb6:      	movq	0x8(%rbx), %rdx
  81bdba:      	movl	$0x4, %r8d
  81bdc0:      	movl	$0xc92ea9, %ecx         # imm = 0xC92EA9
  81bdc5:      	movl	$0x0, %esi
  81bdca:      	movq	%rbx, %rdi
  81bdcd:      	callq	0xc3ef80 <.text+0x839f80>
  81bdd2:      	jmp	0x81be0a <.text+0x416e0a>
  81bdd4:      	movq	0x8(%rbx), %rdx
  81bdd8:      	movl	$0x3, %r8d
  81bdde:      	movl	$0xd35388, %ecx         # imm = 0xD35388
  81bde3:      	movl	$0x0, %esi
  81bde8:      	movq	%rbx, %rdi
  81bdeb:      	callq	0xc3ef80 <.text+0x839f80>
  81bdf0:      	jmp	0x81be0a <.text+0x416e0a>
  81bdf2:      	movq	%rax, %rbp
  81bdf5:      	movq	(%rbx), %rdi
  81bdf8:      	cmpq	%r13, %rdi
  81bdfb:      	je	0x81be02 <.text+0x416e02>
  81bdfd:      	callq	0xbe8220 <.text+0x7e3220>
  81be02:      	movq	%rbp, %rdi
  81be05:      	callq	0xc86e00 <.text+0x881e00>
  81be0a:      	movq	%rbx, %rax
  81be0d:      	addq	$0x8, %rsp
  81be11:      	popq	%rbx
  81be12:      	popq	%rbp
  81be13:      	popq	%r12
  81be15:      	popq	%r13
  81be17:      	retq
  81be18:      	pushq	%rbp
  81be19:      	pushq	%rbx
  81be1a:      	subq	$0x28, %rsp
  81be1e:      	callq	0x64309e <.text+0x23e09e>
  81be23:      	movq	%rax, %rbx
  81be26:      	movq	(%rax), %rax
  81be29:      	movq	0x78(%rax), %rbp
  81be2d:      	movq	0x5d71b1c(%rip), %rsi   # 0x658d950
  81be34:      	leaq	0x10(%rsp), %rax
  81be39:      	movq	%rax, (%rsp)
  81be3d:      	movq	$-0x1, %rdx
  81be44:      	testq	%rsi, %rsi
  81be47:      	je	0x81be5e <.text+0x416e5e>
  81be49:      	movq	%rdx, %rcx
  81be4c:      	movl	$0x0, %eax
  81be51:      	movq	%rsi, %rdi
  81be54:      	repne		scasb	%es:(%rdi), %al
  81be56:      	notq	%rcx
  81be59:      	leaq	-0x1(%rsi,%rcx), %rdx
  81be5e:      	subq	$0x8, %rsp
  81be62:      	pushq	$0x0
  81be64:      	leaq	0x10(%rsp), %rdi
  81be69:      	callq	0x40eb78 <.text+0x9b78>
  81be6e:      	addq	$0x10, %rsp
  81be72:      	movq	%rsp, %rsi
  81be75:      	movq	%rbx, %rdi
  81be78:      	callq	*%rbp
  81be7a:      	movq	(%rsp), %rdi
  81be7e:      	leaq	0x10(%rsp), %rax
  81be83:      	cmpq	%rax, %rdi
  81be86:      	je	0x81be8d <.text+0x416e8d>
  81be88:      	callq	0xbe8220 <.text+0x7e3220>
  81be8d:      	addq	$0x28, %rsp
  81be91:      	popq	%rbx
  81be92:      	popq	%rbp
  81be93:      	retq
  81be94:      	movq	%rax, %rbx
  81be97:      	movq	(%rsp), %rdi
  81be9b:      	leaq	0x10(%rsp), %rax
  81bea0:      	cmpq	%rax, %rdi
  81bea3:      	je	0x81beaa <.text+0x416eaa>
  81bea5:      	callq	0xbe8220 <.text+0x7e3220>
  81beaa:      	movq	%rbx, %rdi
  81bead:      	callq	0xc86e00 <.text+0x881e00>
  81beb2:      	pushq	%rbp
  81beb3:      	movq	%rsp, %rbp
  81beb6:      	pushq	%r15
  81beb8:      	pushq	%r14
  81beba:      	pushq	%r13
  81bebc:      	pushq	%r12
  81bebe:      	pushq	%rbx
  81bebf:      	subq	$0x108, %rsp            # imm = 0x108
  81bec6:      	movq	%rdi, %r15
  81bec9:      	movq	%rdx, %r12
  81becc:      	movl	%ecx, %ebx
  81bece:      	movq	%r8, -0x108(%rbp)
  81bed5:      	movl	%r9d, -0x100(%rbp)
  81bedc:      	callq	0x40f720 <.text+0xa720>
  81bee1:      	movq	%rax, %r13
  81bee4:      	testq	%rax, %rax
  81bee7:      	je	0x81bef1 <.text+0x416ef1>
  81bee9:      	movq	(%rax), %rax
  81beec:      	movq	%r13, %rdi
  81beef:      	callq	*(%rax)
  81bef1:      	callq	0x567048 <.text+0x162048>
  81bef6:      	movq	%rax, %r14
  81bef9:      	testq	%rax, %rax
  81befc:      	je	0x81bf06 <.text+0x416f06>
  81befe:      	movq	(%rax), %rax
