"""Drawing the pool, the fish, the food and the jellyfish with raylib's shapes, the water coloured by the level."""

import from math { sin }
import from raylib {
    Color,
    DrawCircle,
    DrawCircleSector,
    DrawEllipse,
    DrawLineEx,
    DrawRectangle,
    DrawRectangleGradientV,
    DrawTriangle,
    Vector2,
}

obj Water {
    has top: Color,
        deep: Color;
}

glob WATERS: list[Water] = [
    Water(top=Color(r=40, g=150, b=190, a=255), deep=Color(r=8, g=40, b=80, a=255)),
    Water(top=Color(r=40, g=170, b=150, a=255), deep=Color(r=6, g=60, b=60, a=255)),
    Water(top=Color(r=90, g=120, b=200, a=255), deep=Color(r=24, g=26, b=90, a=255)),
    Water(top=Color(r=150, g=100, b=180, a=255), deep=Color(r=40, g=16, b=70, a=255)),
    Water(top=Color(r=60, g=90, b=120, a=255), deep=Color(r=4, g=10, b=28, a=255)),
];

def draw_pool(clock: float, level: int);
def draw_fish(fish: Fish, blink: bool);
def draw_food(food: Food);
def draw_jelly(jelly: Jelly);
def draw_tri(a: Vector2, b: Vector2, c: Vector2, tint: Color);
def draw_world(game: Game);
