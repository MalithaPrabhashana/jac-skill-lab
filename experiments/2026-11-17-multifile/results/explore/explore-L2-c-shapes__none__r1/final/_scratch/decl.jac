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
    has w: float;
    has h: float;
}
