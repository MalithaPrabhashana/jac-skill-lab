# expect: E2349 x2
def same[T](x: T) -> T;

impl same[T](x: T) -> T asm sysv {
    mov rax, rdi;
    ret;
}

impl same[T](x: T) -> T {
    return x;
}

obj Counter {
    has n: int = 0;

    def next -> int;
}

impl Counter.next -> int asm sysv {
    mov rax, [rdi];
    ret;
}

impl Counter.next -> int {
    return self.n + 1;
}

with entry {
    print(same(1), Counter().next());
}
