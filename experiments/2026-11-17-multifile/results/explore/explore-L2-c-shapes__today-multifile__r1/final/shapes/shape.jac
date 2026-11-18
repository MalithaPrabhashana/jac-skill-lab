obj Shape {
    def area -> float abst;
    def perimeter -> float abst;
}

obj Circle(Shape) {
    has radius: float;
    override def area -> float;
    override def perimeter -> float;
}

obj Rect(Shape) {
    has width: float;
    has height: float;
    override def area -> float;
    override def perimeter -> float;
}

obj Triangle(Shape) {
    has a: float;
    has b: float;
    has c: float;
    override def area -> float;
    override def perimeter -> float;
}
