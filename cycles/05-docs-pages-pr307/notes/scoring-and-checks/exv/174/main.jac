def area(w: int, h: int = 1) -> int {
    return w * h;
}

def make_counter -> Callable[[], int] {
    count = 0;
    def step -> int {
        count += 1;
        return count;
    }
    return step;
}

with entry {
    print(area(3, 4), area(5), area(h=2, w=3));
    double = lambda (x: int) -> int { return x * 2; };
    print(double(4), sorted(["bb", "a", "ccc"], key=lambda (s: str) -> int { len(s) }));
    c = make_counter();
    print(c(), c());
}
