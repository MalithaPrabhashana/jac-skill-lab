def total(n: int, acc: int) -> int {
    if n == 0 {
        return acc;
    }
    return tail total(n - 1, acc + n);
}

with entry {
    print(total(100000, 0));
}
