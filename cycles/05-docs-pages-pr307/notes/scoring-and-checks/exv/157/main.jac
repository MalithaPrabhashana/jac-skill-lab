obj Point {
    has x: int,
        y: int;
}

with entry {
    p = Point(x=1, y=2);
    print(p.x + p.y);
}
