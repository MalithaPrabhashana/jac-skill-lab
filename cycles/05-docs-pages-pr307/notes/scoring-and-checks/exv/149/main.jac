# expect: E2364
asm endless(reg) {
    inc reg;
    endless(reg);
}

def bumped(a: int) -> int;

impl bumped(a: int) -> int asm sysv {
    mov rax, rdi;
    endless(rax);
    ret;
}

impl bumped(a: int) -> int {
    return a + 1;
}

with entry {
    print(bumped(2));
}
