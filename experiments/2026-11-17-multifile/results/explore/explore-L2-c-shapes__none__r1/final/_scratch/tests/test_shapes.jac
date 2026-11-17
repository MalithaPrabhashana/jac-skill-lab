import from shapes.shape { Circle }

test "circle_area" {
    c = Circle(radius=2.0);
    assert c.area() == 3.14159 * 4.0;
}
