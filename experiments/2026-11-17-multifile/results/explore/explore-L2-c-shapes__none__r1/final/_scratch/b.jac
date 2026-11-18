obj Shape {
    def area -> float abst;
    def perimeter -> float abst;
}

obj Circle(Shape) {
    has radius: float;
    def area -> float;
    def perimeter -> float;
}

impl Circle.area -> float {
    return 3.14159 * self.radius * self.radius;
}

impl Circle.perimeter -> float {
    return 2.0 * 3.14159 * self.radius;
}
