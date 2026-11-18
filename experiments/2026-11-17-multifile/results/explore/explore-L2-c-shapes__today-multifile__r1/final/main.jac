import from shapes.shape { Shape, Circle, Rect, Triangle }
import from shapes.compare { largest_area }

with entry:__main__ {
    shapes: list[Shape] = [
        Circle(radius=3.0),
        Rect(width=4.0, height=5.0),
        Triangle(a=3.0, b=4.0, c=5.0),
    ];

    for shape in shapes {
        print(f"{shape}: area={shape.area():.2f}, perimeter={shape.perimeter():.2f}");
    }

    biggest: Shape = largest_area(shapes);
    print(f"Largest shape: {biggest} with area {biggest.area():.2f}");
}
