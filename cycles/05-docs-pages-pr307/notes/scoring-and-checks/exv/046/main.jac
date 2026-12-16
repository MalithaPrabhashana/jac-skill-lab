import from jaclang.comptime { inline, align, target }

comptime def hot(f: Callable) {
    inline(f);
    comptime if target().arch == "x86_64" {
        align(f, 32);
    }
}

comptime def aligned_to(f: Callable, n: int) {
    align(f, n);
}

@hot
def squared(x: int) -> int {
    return x * x;
}

@aligned_to(64)
def halved(x: int) -> int {
    return x // 2;
}

with entry {
    print(squared(4), halved(10));
}
