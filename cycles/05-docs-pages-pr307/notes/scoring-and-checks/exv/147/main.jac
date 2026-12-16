# expect: E2362
def twice(a: int) -> int;

impl twice(a: int) -> int asm sysv {
    mov rax, rdi;
    doubled(rax);
    ret;
}

impl twice(a: int) -> int {
    return a * 2;
}

with entry {
    print(twice(2));
}
