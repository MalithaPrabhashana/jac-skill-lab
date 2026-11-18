import math;

impl Circle.area -> float {
    return math.pi * self.radius * self.radius;
}

impl Circle.perimeter -> float {
    return 2.0 * math.pi * self.radius;
}

impl Rect.area -> float {
    return self.width * self.height;
}

impl Rect.perimeter -> float {
    return 2.0 * (self.width + self.height);
}

impl Triangle.area -> float {
    s = self.perimeter() / 2.0;
    return math.sqrt(s * (s - self.side_a) * (s - self.side_b) * (s - self.side_c));
}

impl Triangle.perimeter -> float {
    return self.side_a + self.side_b + self.side_c;
}
