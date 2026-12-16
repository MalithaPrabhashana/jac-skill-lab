"""Drawing the pool and what swims in it with simple shapes: water, tide, sand, weed, the fish, food and jellyfish."""

import from math { sin, cos }
import from raylib {
    Color,
    DrawCircle,
    DrawCircleSector,
    DrawCircleV,
    DrawEllipse,
    DrawLineEx,
    DrawRectangle,
    DrawRectangleGradientV,
    DrawTriangle,
    Vector2,
}

glob WATERS: list[tuple[int, int, int]] = [
    (40, 150, 190),
    (30, 120, 170),
    (60, 100, 160),
    (70, 70, 140),
    (40, 60, 110),
    (25, 45, 80),
];

def shade(rgb: tuple[int, int, int], k: float, alpha: int = 255) -> Color;
def triangle(a: Vector2, b: Vector2, c: Vector2, tint: Color);
def draw_water(level: int, clock: float);
def draw_floor(clock: float);
def draw_fish(fish: Fish, clock: float, shown: bool);
def draw_food(food: Food);
def draw_jelly(jelly: Jelly);
def draw_tide(level: int, rise: float, clock: float);
