"""The words over the pool: the HUD while playing, and the title, pause, name, game over and win screens."""

import from raylib {
    Color,
    DrawRectangle,
    DrawRectangleLines,
    DrawRectangleRounded,
    DrawText,
    MeasureText,
    Rectangle,
}

def draw_screen(game: Game);
def draw_hud(game: Game);
def draw_title(game: Game);
def draw_paused;
def draw_naming(game: Game);
def draw_end(game: Game);
def draw_board(board: Board, rank: int, top: int);
def panel(x: int, y: int, w: int, h: int);
def text_mid(words: str, y: int, size: int, c: Color);
