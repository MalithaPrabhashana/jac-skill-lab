"""Drawing the pool and what swims in it, all in shapes."""

import from math { sin }
import from raylib {
    Color,
    DrawCircle,
    DrawCircleSector,
    DrawCircleV,
    DrawLineEx,
    DrawEllipse,
    DrawRectangle,
    DrawRectangleGradientV,
    DrawTriangle,
    Vector2,
}

def shade(c: Color, k: float) -> Color;

def tri(ax: float, ay: float, x1: float, y1: float, x2: float, y2: float, c: Color);

def draw_pool(water: Color, clock: float);

def draw_fish(fish: Fish, body: Color);

def draw_food(food: Food);
def draw_jelly(jelly: Jelly, clock: float);
def water_for(level: int) -> Color;
def draw_game(game: Game);
