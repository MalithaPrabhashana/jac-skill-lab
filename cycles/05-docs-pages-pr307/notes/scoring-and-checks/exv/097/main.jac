glob calls = 0;

def counter -> Callable[[], int] {
    count = 0;
    def step -> int {
        count += 1;
        calls += 1;
        return count;
    }
    return step;
}

with entry {
    c = counter();
    d = counter();
    print(c(), c(), d(), calls);

    for i in range(3) {
        last = i * 2;
    }
    print(i, last);
    print([j * j for j in range(3)]);
}
