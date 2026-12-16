# expect: E2363
asm moved(dst, src) {
    mov dst, src;
}

def same(a: int) -> int;

impl same(a: int) -> int asm sysv {
    moved(rax);
    ret;
}

impl same(a: int) -> int {
    return a;
}

with entry {
    print(same(2));
}
