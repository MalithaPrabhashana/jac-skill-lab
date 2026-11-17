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
    s: float = self.perimeter() / 2.0;
    return math.sqrt(s * (s - self.a) * (s - self.b) * (s - self.c));
}

impl Triangle.perimeter -> float {
    return self.a + self.b + self.c;
}
