    .section .rodata
prompt1:    .asciz "Enter first string: "
prompt2:    .asciz "Enter second string: "
outmsg:     .asciz "Hamming Distance: %ld\n"

# sets the max bits for each strings
    .section .bss
    .lcomm str1, 256
    .lcomm str2, 256


# gets 
    .section .text
    .globl main
    .extern printf
    .extern fgets
    .extern strlen
    .extern stdin


hamming_distance:
    pushq %rbx                # we use bl, and RBX is callee-saved

    xorl %eax, %eax           # rax = total = 0
    testq %rdx, %rdx
    jz .hd_done

.hd_char_loop:
    # load bytes
    movzbl (%rdi), %ebx       # ebx = (unsigned char)*s1
    movzbl (%rsi), %ecx       # ecx = (unsigned char)*s2
    xorl %ecx, %ebx           # ebx = xor byte (diff bits)

    # count 1-bits in BL by shifting
.hd_bit_loop:
    testb %bl, %bl
    jz .hd_next_char

    movb %bl, %cl
    andb $1, %cl              # cl = bl & 1  (0 or 1)
    addq %rcx, %rax           # add 0/1 to total (rcx has cl in low byte)

    shrb $1, %bl
    jmp .hd_bit_loop

.hd_next_char:
    incq %rdi                 # s1++
    incq %rsi                 # s2++
    decq %rdx                 # n--
    jnz .hd_char_loop

.hd_done:
    popq %rbx
    ret

main:
    pushq %rbp
    movq %rsp, %rbp

    # printf("Enter first string: ")
    leaq prompt1(%rip), %rdi
    xorl %eax, %eax           # SysV ABI: AL=0 for variadic calls
    call printf

    # fgets(str1, 256, stdin)
    leaq str1(%rip), %rdi
    movl $256, %esi
    movq stdin(%rip), %rdx
    call fgets

    # printf("Enter second string: ")
    leaq prompt2(%rip), %rdi
    xorl %eax, %eax
    call printf

    # fgets(str2, 256, stdin)
    leaq str2(%rip), %rdi
    movl $256, %esi
    movq stdin(%rip), %rdx
    call fgets

    # Strip newline from str1: replace '\n' with '\0'
    leaq str1(%rip), %rdi
    call strlen               # rax = len
    testq %rax, %rax
    jz .strip2
    leaq str1(%rip), %rdi
    addq %rax, %rdi
    decq %rdi
    cmpb $10, (%rdi)          # '\n' == 10
    jne .strip2
    movb $0, (%rdi)

.strip2:
    # Strip newline from str2
    leaq str2(%rip), %rdi
    call strlen
    testq %rax, %rax
    jz .lens
    leaq str2(%rip), %rdi
    addq %rax, %rdi
    decq %rdi
    cmpb $10, (%rdi)
    jne .lens
    movb $0, (%rdi)

.lens:
    # len1 = strlen(str1)
    leaq str1(%rip), %rdi
    call strlen
    movq %rax, %r8            # r8 = len1

    # len2 = strlen(str2)
    leaq str2(%rip), %rdi
    call strlen
    movq %rax, %r9            # r9 = len2

    # n = min(len1, len2) in rdx
    movq %r8, %rdx            # rdx = len1
    cmpq %r9, %rdx
    jle .have_min
    movq %r9, %rdx            # rdx = len2


.have_min:

    # call hamming_distance(str1, str2, n)
    leaq str1(%rip), %rdi
    leaq str2(%rip), %rsi
    call hamming_distance     # rax = answer

    # printf("Hamming Distance: %ld\n", answer)
    movq %rax, %rsi
    leaq outmsg(%rip), %rdi
    xorl %eax, %eax
    call printf

    movl $0, %eax
    leave
    ret

    .section .note.GNU-stack,"",@progbits
