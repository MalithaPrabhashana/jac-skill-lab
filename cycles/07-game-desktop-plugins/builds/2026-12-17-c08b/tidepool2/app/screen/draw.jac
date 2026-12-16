"""Drawing the pool and what swims in it, with raylib's shapes."""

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
import from math { sin }

def shade(c: Color, k: float) -> Color;
def tri(x1: float, y1: float, x2: float, y2: float, x3: float, y3: float, c: Color);
def draw_pool(water: Color, clock: float);
def draw_fish(fish: Fish);
def draw_food(food: Food);
def draw_jelly(jelly: Jelly, clock: float);
def tint_color(t: Tint) -> Color;
