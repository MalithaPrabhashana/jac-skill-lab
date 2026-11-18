import from shapes.shape { Shape, Circle, Rect, Triangle }
import from shapes.compare { largest_area }

with entry {
    shapes: list[Shape] = [
        Circle(radius=2.0),
        Rect(width=3.0, height=4.0),
        Triangle(side_a=3.0, side_b=4.0, side_c=5.0),
    ];

    for s in shapes {
        print(f"{s}: area={s.area()}, perimeter={s.perimeter()}");
    }

    biggest = largest_area(shapes);
    print(f"Largest shape: {biggest}");
}
