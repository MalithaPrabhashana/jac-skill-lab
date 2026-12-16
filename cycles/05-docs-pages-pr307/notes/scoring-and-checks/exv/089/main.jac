with entry {
    (a, b) = (1, "two");
    (a, b) = (a + 1, b.upper());
    (m, (n, o)) = (1, (2, 3));
    print(a, b, m, n, o);

    xs = [1, 2, 3];
    (xs[0], xs[2]) = (xs[2], xs[0]);
    print(xs);

    try {
        (c, d) = xs;
    } except ValueError as e {
        print(e);
    }
    letters: Iterable[str] = "ab";
    (c1, c2) = letters;
    print(c1, c2);
    try {
        (p, q, r) = letters;
    } except ValueError as e {
        print(e);
    }
}
