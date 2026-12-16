with entry {
    x = 1;
    del x;
    try {
        print(x);
    } except UnboundLocalError {
        print("x is unbound");
    }
    x = 2;

    d = {"a": 1, "b": 2};
    xs = [0, 1, 2, 3, 4];
    del d["a"], xs[0];
    del xs[::2];
    print(x, d, xs);
}
