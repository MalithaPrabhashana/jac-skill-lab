import from .shape { Shape }

def largest_area(shapes: list[Shape]) -> Shape {
    largest: Shape = shapes[0];
    for shape in shapes[1:] {
        if shape.area() > largest.area() {
            largest = shape;
        }
    }
    return largest;
}
