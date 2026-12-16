"""The screens over the pool: the title, the pause, entering a name, and the end with the score and the high scores."""

import from raylib {
    Color,
    DrawRectangle,
    DrawRectangleLinesEx,
    DrawRectangleRounded,
    MeasureText,
    Rectangle,
}

glob INK: Color = Color(r=245, g=250, b=255, a=255),
     DIM: Color = Color(r=190, g=225, b=240, a=255),
     GOLD: Color = Color(r=255, g=214, b=90, a=255);

def panel(x: float, y: float, w: float, h: float);
def blink_on(clock: float) -> bool;
def draw_title(game: Game);
def draw_paused;
def draw_naming(game: Game);
def draw_table(scores: Scores, top: int, fresh: int);
def draw_ending(game: Game);
