"""Declarations for the shape hierarchy. Bodies live in shape.impl.jac."""

obj Shape {
    def area -> float abst;
    def perimeter -> float abst;
}

obj Circle(Shape) {
    has radius: float;

    def area -> float;
    def perimeter -> float;
}

obj Rect(Shape) {
    has width: float;
    has height: float;

    def area -> float;
    def perimeter -> float;
}

obj Triangle(Shape) {
    has side_a: float;
    has side_b: float;
    has side_c: float;

    def area -> float;
    def perimeter -> float;
}
