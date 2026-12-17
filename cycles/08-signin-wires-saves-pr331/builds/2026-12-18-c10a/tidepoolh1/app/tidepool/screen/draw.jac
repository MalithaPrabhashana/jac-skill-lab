"""Drawing each screen of tidepool: the title, the pool, the pause, the name entry and the two ends."""

import from raylib {
    BeginDrawing,
    ClearBackground,
    Color,
    DrawCircleV,
    DrawLineV,
    DrawRectangle,
    DrawText,
    DrawTriangle,
    EndDrawing,
    MeasureText,
    RAYWHITE,
    Vector2,
}

glob GOLD_COLOUR: Color = Color(r=255, g=214, b=90, a=255),
     SHADE_COLOUR: Color = Color(r=20, g=60, b=90, a=255);

def draw_centered(text: str, y: int, size: int, colour: Color);

def draw_jelly(jelly: Jelly);

def draw_board(board: HighScores, top: int);

def draw_pool(game: Game);

def draw_title(board: HighScores);

def draw_end(title: str, game: Game);

def draw_entering(game: Game);

def draw_frame(game: Game);
