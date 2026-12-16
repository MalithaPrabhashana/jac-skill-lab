"""The words on screen while playing: the score, the level, the lives, and the banner as the tide comes in."""

import from raylib { Color, DrawCircle, DrawRectangle, DrawText, MeasureText, Vector2 }

def text_shadowed(words: str, x: int, y: int, size: int, tint: Color);
def text_centered(words: str, y: int, size: int, tint: Color);
def draw_heart(x: float, y: float, size: float, tint: Color);
def draw_hud(game: Game);
def draw_banner(game: Game);
