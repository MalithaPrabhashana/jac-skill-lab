obj Stack {
    has items: list[int] = [];

    """Put x on top."""
    def push(x: int);
}

impl Stack.push(x: int) {
    self.items.append(x);
}

with entry {
    s = Stack();
    s.push(1);
    print(s.items);
}
