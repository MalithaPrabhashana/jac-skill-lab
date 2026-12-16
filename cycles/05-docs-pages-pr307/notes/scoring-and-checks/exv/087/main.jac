obj Point {
    has x: int = 0;
}

with entry {
    count = 1;
    ratio: float = 2;
    xs = ys = [0];
    ys.append(1);
    p = Point();
    p.x = 4;
    xs[0] = 7;
    print(count, ratio, xs, ys, p.x);
}
