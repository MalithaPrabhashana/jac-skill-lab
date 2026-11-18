import math;
import from shapes.shape { Circle, Rect, Triangle }
import from shapes.compare { largest_area }

test "circle area and perimeter" {
    c = Circle(radius=2.0);
    assert abs(c.area() - math.pi * 4.0) < 0.0001;
    assert abs(c.perimeter() - math.pi * 4.0) < 0.0001;
}

test "rect area and perimeter" {
    r = Rect(width=3.0, height=4.0);
    assert r.area() == 12.0;
    assert r.perimeter() == 14.0;
}

test "triangle area and perimeter" {
    t = Triangle(a=3.0, b=4.0, c=5.0);
    assert t.perimeter() == 12.0;
    assert abs(t.area() - 6.0) < 0.0001;
}

test "largest area picks biggest" {
    c = Circle(radius=1.0);
    r = Rect(width=10.0, height=10.0);
    t = Triangle(a=3.0, b=4.0, c=5.0);
    biggest = largest_area([c, r, t]);
    assert biggest == r;
}
