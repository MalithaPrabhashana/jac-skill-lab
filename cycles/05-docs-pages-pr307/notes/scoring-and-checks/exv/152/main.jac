# expect: E5114
def total(n: int, acc: int) -> int {
    if n == 0 {
        return acc;
    }
    try {
        return tail total(n - 1, acc + n);
    } finally {
        print("done");
    }
}
