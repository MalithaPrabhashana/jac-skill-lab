# expect: E5094
node Stop {
    has n: int = 0;
}

with entry {
    print([?:Stop]);
}
