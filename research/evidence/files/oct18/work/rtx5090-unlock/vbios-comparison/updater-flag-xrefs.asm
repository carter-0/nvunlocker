  832b06:      	movq	%rax, %rbx
  832b09:      	jmp	0x832954 <.text+0x42d954>
  832b0e:      	movq	$0x0, -0x290(%rbp)
  832b19:      	movq	$0x0, -0x288(%rbp)
  832b24:      	movq	$0x0, -0x280(%rbp)
  832b2f:      	testb	$0x8, 0xd5abe0(%rip)    # 0x158d716
  832b36:      	jne	0x832b72 <.text+0x42db72>
  832b38:      	testb	$0x20, 0xd5abd7(%rip)   # 0x158d716
  832b3f:      	je	0x832c41 <.text+0x42dc41>
  832b45:      	movq	-0x2b8(%rbp), %rax
  832b4c:      	movq	0x8(%rax), %rbx
  832b50:      	movq	(%rbx), %rax
  832b53:      	movq	0xa0(%rax), %r12
--
  832ca2:      	cmpq	%rax, %rdi
  832ca5:      	je	0x832cac <.text+0x42dcac>
  832ca7:      	callq	0xbe8220 <.text+0x7e3220>
  832cac:      	testb	%bl, %bl
  832cae:      	jne	0x832b45 <.text+0x42db45>
  832cb4:      	testb	$-0x80, 0xd5aa5b(%rip)  # 0x158d716
  832cbb:      	jne	0x832f0e <.text+0x42df0e>
  832cc1:      	testb	$0x1, 0xd5aa50(%rip)    # 0x158d718
  832cc8:      	jne	0x832fdd <.text+0x42dfdd>
  832cce:      	testb	$0x20, 0xd5aa42(%rip)   # 0x158d717
  832cd5:      	jne	0x8330ac <.text+0x42e0ac>
  832cdb:      	testb	$-0x80, 0xd5aa35(%rip)  # 0x158d717
  832ce2:      	jne	0x83317b <.text+0x42e17b>
  832ce8:      	testb	$0x10, 0xd5aa27(%rip)   # 0x158d716
  832cef:      	jne	0x83324a <.text+0x42e24a>
  832cf5:      	testb	$0x4, 0xd5aa1b(%rip)    # 0x158d717
  832cfc:      	jne	0x833319 <.text+0x42e319>
  832d02:      	testb	$0x8, 0xd5aa0e(%rip)    # 0x158d717
  832d09:      	jne	0x8333e8 <.text+0x42e3e8>
  832d0f:      	testb	$0x40, 0xd5aa00(%rip)   # 0x158d716
  832d16:      	jne	0x8334b7 <.text+0x42e4b7>
  832d1c:      	testb	$0x8, 0xd5a9f5(%rip)    # 0x158d718
  832d23:      	jne	0x833586 <.text+0x42e586>
  832d29:      	testb	$0x10, 0xd5a9e8(%rip)   # 0x158d718
  832d30:      	jne	0x833655 <.text+0x42e655>
  832d36:      	movq	-0x2b8(%rbp), %rcx
  832d3d:      	movq	0x50(%rcx), %rax
  832d41:      	cmpq	0x58(%rcx), %rax
  832d45:      	je	0x832d65 <.text+0x42dd65>
  832d47:      	movq	(%rax), %rax
  832d4a:      	movzwl	0x1b(%rax), %eax
  832d4e:      	cmpw	$-0x1, %ax
  832d52:      	jne	0x833724 <.text+0x42e724>
  832d58:      	testb	$0x2, 0xd5a9b9(%rip)    # 0x158d718
  832d5f:      	jne	0x83399f <.text+0x42e99f>
  832d65:      	movq	-0x288(%rbp), %rax
  832d6c:      	movq	%rax, %r15
  832d6f:      	movq	-0x290(%rbp), %rbx
  832d76:      	cmpq	%rbx, %rax
--
  85f70c:      	movq	(%rdx,%rax), %rbx
  85f710:      	cmpb	$0x0, 0x5f(%rbx)
  85f714:      	jne	0x85f720 <.text+0x45a720>
  85f716:      	cmpl	$-0x1, 0x60(%rbx)
  85f71a:      	je	0x85ee52 <.text+0x459e52>
  85f720:      	testb	$0x4, 0xd2dff1(%rip)    # 0x158d718
  85f727:      	jne	0x85ee6b <.text+0x459e6b>
  85f72d:      	movl	$0xb, %edx
  85f732:      	movl	$0xd509ce, %esi         # imm = 0xD509CE
  85f737:      	leaq	-0x1b0(%rbp), %rdi
  85f73e:      	callq	0xbf40d0 <.text+0x7ef0d0>
--
  8d5eb4:      	pushq	%r13
  8d5eb6:      	pushq	%r12
  8d5eb8:      	pushq	%rbx
  8d5eb9:      	subq	$0x500, %rsp            # imm = 0x500
  8d5ec0:      	movq	%rdi, %r14
  8d5ec3:      	movl	0xcb784d(%rip), %eax    # 0x158d716
  8d5ec9:      	movl	%eax, %ecx
  8d5ecb:      	andl	$0x10, %ecx
  8d5ece:      	movl	%ecx, %r15d
  8d5ed1:      	andl	$0x20, %eax
  8d5ed4:      	movl	%eax, %r12d
--
  8ec914:      	leaq	0x48(%rbx), %rdi
  8ec918:      	callq	0x81aeaa <.text+0x415eaa>
  8ec91d:      	jmp	0x8ec839 <.text+0x4e7839>
  8ec922:      	movq	0x68(%r15), %rax
  8ec926:      	movl	$0x0, 0x60(%rax,%r14)
  8ec92f:      	testb	$0x4, 0xca0de2(%rip)    # 0x158d718
  8ec936:      	jne	0x8ec94e <.text+0x4e794e>
  8ec938:      	movq	0x68(%r15), %rax
  8ec93c:      	movq	(%rax,%r14), %rdi
  8ec940:      	movq	(%rdi), %rax
  8ec943:      	callq	*0x130(%rax)
--
  8ecf83:      	testq	%r12, %r12
  8ecf86:      	je	0x8ecf91 <.text+0x4e7f91>
  8ecf88:      	movq	(%r12), %rax
  8ecf8c:      	movq	%r12, %rdi
  8ecf8f:      	callq	*(%rax)
  8ecf91:      	testb	$0x4, 0xca0780(%rip)    # 0x158d718
  8ecf98:      	jne	0x8ecfb7 <.text+0x4e7fb7>
  8ecf9a:      	movq	(%r12), %rax
  8ecf9e:      	movq	0x418(%rax), %rcx
  8ecfa5:      	movq	%rcx, -0x138(%rbp)
  8ecfac:      	movq	%r12, %rdi
