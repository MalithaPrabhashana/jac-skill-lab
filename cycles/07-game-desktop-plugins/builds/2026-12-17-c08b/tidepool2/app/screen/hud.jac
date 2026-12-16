"""The words over the pool: the score, level and lives bar, and the title, pause, tide and end screens."""

import from raylib {
    Color,
    DrawEllipse,
    DrawRectangle,
    DrawRectangleRounded,
    DrawRectangleRoundedLinesEx,
    DrawText,
    MeasureText,
    Rectangle,
}
import from math { sin }

glob WHITE_INK: Color = Color(r=255, g=255, b=255, a=255),
     SOFT_INK: Color = Color(r=200, g=230, b=240, a=255),
     GOLD_INK: Color = Color(r=255, g=210, b=90, a=255),
     PANEL: Color = Color(r=8, g=24, b=40, a=200);

def say(text: str, cx: float, y: float, size: int, ink: Color);
def panel(x: float, y: float, w: float, h: float);
def draw_life(x: float, y: float);
def draw_hud(game: Game);
def draw_board(game: Game, cx: float, y: float);
def draw_title(game: Game);
def draw_paused;
def draw_tide(game: Game);
def draw_end(game: Game);
def draw_screens(game: Game);
