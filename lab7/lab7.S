.data
#64-bit seed for our LCG, starts at 1 as required
seed:
    .quad 1

    .text


    .globl randint
randint:

    movq    seed(%rip), %rax #rax = current seed
    movabs  $6364136223846793005, %r8
    imulq   %r8, %rax #rax = seed * constant
    addq    $1, %rax  #rax = seed * constant + 1
    movq    %rax, seed(%rip) #store new seed back
    shrq    $33, %rax #logical shift (unsigned) right by 33

    ret

    
    .globl fill_array
fill_array:
    push    %rbx  #save callee saved regs to use
    push    %r12
    push    %r13

    movq    %rdi, %r12 #r12 = array pointer
    movq    %rsi, %r13 #r13 = length         
    xorq    %rbx, %rbx #rbx = i = 0

fill_loop:
    cmpq    %r13, %rbx
    jge     fill_done

    call    randint  #rax = random 64-bit value
    andq    $0xff, %rax             
    subq    $128, %rax  #shift into range -128 to 127

    movq    %rax, (%r12,%rbx,8)  #array[i] = rax

    incq    %rbx
    jmp     fill_loop

fill_done:
    pop     %r13
    pop     %r12
    pop     %rbx
    ret

   
    .globl dot
dot:
    xorq    %rax, %rax #accumulator = 0
    xorq    %rcx, %rcx             # i = 0

dot_loop:
    cmpq    %rdx, %rcx
    jge     dot_done

    movq    (%rdi,%rcx,8), %r8 #r8 = arr1[i]
    imulq   (%rsi,%rcx,8), %r8  #r8 = arr1[i] * arr2[i]
    addq    %r8, %rax #accumulator += r8

    incq    %rcx
    jmp     dot_loop

dot_done:
    ret

  
   
    .globl dot_struct
dot_struct:
    xorq    %rax, %rax #accumulator = 0
    xorq    %rcx, %rcx #i = 0

ds_loop:
    cmpq    %rsi, %rcx
    jge     ds_done

    movq    %rcx, %r9
    shlq    $4, %r9   #r9 = i * 16 

    movq    (%rdi,%r9), %r8  #r8 = pairs[i].a
    imulq   8(%rdi,%r9), %r8  #r8 = pairs[i].a * pairs[i].b
    addq    %r8, %rax   #accumulator += r8

    incq    %rcx
    jmp     ds_loop

ds_done:
    ret