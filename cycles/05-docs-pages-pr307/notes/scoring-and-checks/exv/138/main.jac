# expect: E2348
def twice(x: int) -> int;

impl twice(x: int) -> int asm fastcall {
    lea rax, [rcx + rcx];
    ret;
}

impl twice(x: int) -> int {
    return x + x;
}

with entry {
    print(twice(21));
}
