impl draw_hud(game: Game) {
    DrawText(f"score {game.score}", 16, 12, 28, BLACK);
    DrawText(f"level {game.level}", 16, 46, 20, BLACK);
    DrawText(f"lives {game.lives}", 800, 12, 28, BLACK);
    if game.banner > 0.0 {
        DrawText(f"Level {game.level}: the tide comes in", 200, 290, 36, BLACK);
    }
    if game.paused {
        DrawText("Paused", 380, 290, 48, BLACK);
    }
}
