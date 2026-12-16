import from math { sqrt }

enum Kind {
    SMALL,
    LARGE,
}

obj Point {
    has x: float = 0.0,
        y: float = 0.0;

    def init(x: float, y: float) {
        self.x = x;
        self.y = y;
    }

    static def origin -> Point {
        return Point(0.0, 0.0);
    }

    def norm -> float {
        return sqrt(self.x * self.x + self.y * self.y);
    }
}

def classify(p: Point) -> Kind {
    match (p.x, p.y) {
        case [0.0, 0.0]:
            return Kind.SMALL;
        case _:
            return Kind.LARGE if p.norm() > 1.0 else Kind.SMALL;
    }
}

sem Point.x = "The horizontal coordinate";

with entry {
    print(Point(3.0, 4.0).norm(), classify(Point.origin()));
}
