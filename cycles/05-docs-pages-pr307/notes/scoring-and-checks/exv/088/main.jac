# expect: E1452 x2, E1001, W1051
def branch(c: bool) {
    x = 1;
    if c {
        x = "a";
    }
    v = 1;
    v = 2.5;
    n: int = "s";
    z = None;
    print(x, v, n, z);
}
