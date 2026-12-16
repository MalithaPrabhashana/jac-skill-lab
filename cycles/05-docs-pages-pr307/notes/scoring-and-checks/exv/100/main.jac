# expect: E0020
with entry {
    xs = [1];
    if (xs[0] := 2) {
        print(xs);
    }
}
