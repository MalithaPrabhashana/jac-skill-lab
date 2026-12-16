# expect: E2351 x3
def first(p: ptr[int]) -> int;

impl first(p: ptr[int]) -> int asm sysv {
    mov rax, [rdi += 8];
    align 12;
    ret;
}

impl first(p: ptr[int]) -> int asm aapcs {
    add x0, x0, x1, lsl(2);
    ldr x0, [x0];
    ret;
}

impl first(p: ptr[int]) -> int {
    return p[0];
}
