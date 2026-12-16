# expect: E0083 x3
glob g = 1;

obj Point {
    has x: int = 0;
}

with entry {
    del g;
    del 3;
    p = Point(x=1);
    del p.x;
}
