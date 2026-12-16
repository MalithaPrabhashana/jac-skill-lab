import math;

obj Spot {
    has x: float,
        y: float;
}

glob WIDE: float = 132.0,
     TALL: float = 74.0;

def arrange(count: int, links: list[tuple[int, int]]) -> list[Spot];

def two_lines(name: str, most: int) -> list[str];
