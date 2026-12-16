def logged(f: Callable[[int], int]) -> Callable[[int], int] {
    def wrapped(x: int) -> int {
        print("calling with", x);
        return f(x);
    }
    return wrapped;
}

def double_of(x: int) -> int {
    return x * 2;
}

glob double: Callable[[int], int] = logged(double_of);

with entry {
    print(double(21));
}
