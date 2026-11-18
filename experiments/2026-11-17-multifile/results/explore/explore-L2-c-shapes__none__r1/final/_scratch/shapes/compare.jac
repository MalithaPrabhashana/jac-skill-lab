import from shape { Shape }

def largest(shapes: list[Shape]) -> Shape {
    best = shapes[0];
    for s in shapes {
        if s.area() > best.area() {
            best = s;
        }
    }
    return best;
}
