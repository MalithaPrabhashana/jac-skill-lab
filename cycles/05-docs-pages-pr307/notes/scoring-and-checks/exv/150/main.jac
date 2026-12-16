# expect: E2365
asm moved(dst, src) {
    mov dst, src;
}

with entry {
    held = moved;
}
