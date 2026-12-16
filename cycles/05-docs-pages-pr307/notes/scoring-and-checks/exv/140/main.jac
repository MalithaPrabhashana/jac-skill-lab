# expect: E2350
def total(n: int) -> int;

impl total(n: int) -> int asm sysv {
    xor eax, eax;
again:
    add rax, rdi;
    dec rdi;
again:
    jnz again;
    ret;
}

impl total(n: int) -> int {
    return n * (n + 1) // 2;
}

with entry {
    print(total(10));
}
