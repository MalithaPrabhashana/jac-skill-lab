"""What is written over the pool: the score, level and lives, and the title, pause, name, game over and win screens."""

import from raylib {
    Color,
    DrawEllipse,
    DrawRectangle,
    DrawRectangleRounded,
    DrawText,
    MeasureText,
    Rectangle,
    Vector2,
}

glob INK: Color = Color(r=255, g=255, b=255, a=255),
     GOLD: Color = Color(r=255, g=205, b=90, a=255),
     MUTED: Color = Color(r=190, g=220, b=235, a=255),
     SHADE: Color = Color(r=0, g=16, b=36, a=230);

def draw_centered(text: str, y: int, size: int, tint: Color);
def draw_panel(y: int, height: int);
def draw_hud(game: Game);
def draw_scores(scores: Scores, y: int, mark: int);
def draw_title(arcade: Arcade);
def draw_paused;
def draw_naming(arcade: Arcade);
def draw_ending(arcade: Arcade);
def draw_frame(arcade: Arcade);
