obj A {
    has init: int = 0;
}

def init -> int {
    return 1;
}

with entry {
    print(A().init, init());
}
