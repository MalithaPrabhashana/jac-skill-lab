impl text_shadowed(words: str, x: int, y: int, size: int, tint: Color) {
    DrawText(words, x + 2, y + 2, size, Color(r=0, g=20, b=40, a=150));
    DrawText(words, x, y, size, tint);
}

impl text_centered(words: str, y: int, size: int, tint: Color) {
    text_shadowed(words, (int(WIDTH) - MeasureText(words, size)) // 2, y, size, tint);
}

impl draw_heart(x: float, y: float, size: float, tint: Color) {
    DrawCircle(int(x - size * 0.5), int(y), size * 0.55, tint);
    DrawCircle(int(x + size * 0.5), int(y), size * 0.55, tint);
    triangle(
        Vector2(x=x - size * 1.05, y=y + size * 0.15),
        Vector2(x=x + size * 1.05, y=y + size * 0.15),
        Vector2(x=x, y=y + size * 1.25),
        tint,
    );
}

impl draw_hud(game: Game) {
    DrawRectangle(0, 0, int(WIDTH), int(SURFACE), Color(r=0, g=30, b=50, a=120));
    white = Color(r=245, g=250, b=255, a=255);
    text_shadowed(f"SCORE {game.score}", 16, 11, 24, white);
    text_centered(f"LEVEL {game.level} / {LAST_LEVEL}", 11, 24, white);
    for i in range(START_LIVES) {
        tint = Color(r=255, g=80, b=110, a=255)
            if i < game.lives
            else Color(r=0, g=30, b=50, a=140);
        draw_heart(WIDTH - 30.0 - i * 34.0, 18.0, 10.0, tint);
    }
}

impl draw_banner(game: Game) {
    white = Color(r=245, g=250, b=255, a=255);
    if game.mode == Mode.TIDE {
        text_centered("THE TIDE COMES IN!", 250, 48, white);
        text_centered(f"Level {game.level + 1} is next", 310, 28, white);
    }
}
