impl draw_title(game: Game) {
    DrawText("TIDEPOOL", 300, 120, 80, BLACK);
    DrawText("Eat food to grow. Avoid the jellyfish.", 240, 220, 24, BLACK);
    DrawText("Arrows or WASD move. P pauses.", 290, 254, 24, BLACK);
    DrawText("Press Enter to start", 330, 310, 32, BLACK);
    draw_table(game, 380);
}

impl draw_name(game: Game) {
    blank = "_" * (3 - len(game.name));
    DrawText("New high score!", 310, 150, 48, BLACK);
    DrawText(f"Score {game.score}", 380, 220, 32, BLACK);
    DrawText("Type your three letters", 320, 270, 24, BLACK);
    DrawText(f"{game.name}{blank}", 420, 320, 64, BLACK);
    DrawText("Enter saves it", 370, 420, 24, BLACK);
}

impl draw_end(game: Game) {
    heading = "Game over";
    if game.outcome == "won" {
        heading = "You win!";
    }
    DrawText(heading, 340, 120, 72, BLACK);
    DrawText(f"Score {game.score}", 380, 210, 32, BLACK);
    draw_table(game, 270);
    DrawText("Press Enter for the title", 320, 560, 24, BLACK);
}

impl draw_table(game: Game, top: int) {
    DrawText("Best five", 370, top, 28, BLACK);
    row = top + 40;
    if len(game.best) == 0 {
        DrawText("No scores yet", 370, row, 24, BLACK);
    }
    for (i, item) in enumerate(game.best) {
        DrawText(f"{i + 1}. {item.name}   {item.score:>5}   {item.date}", 320, row, 24, BLACK);
        row += 30;
    }
}
