import from decl { Shape, Circle }

with entry {
    c = Circle(radius=2.0);
    print(c.area());
    print(c.perimeter());
}
