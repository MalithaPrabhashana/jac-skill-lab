impl panel(x: float, y: float, w: float, h: float) {
    DrawRectangleRounded(
        Rectangle(x=x, y=y, width=w, height=h), 0.08, 8, Color(r=0, g=25, b=45, a=225)
    );
}

impl blink_on(clock: float) -> bool {
    return int(clock * 2.0) % 2 == 0;
}

impl draw_title(game: Game) {
    panel(180.0, 90.0, 600.0, 420.0);
    text_centered("TIDEPOOL", 120, 80, GOLD);
    text_centered("You are a small fish in a tide pool.", 222, 22, INK);
    text_centered("Eat the food that drifts down to grow.", 254, 22, INK);
    text_centered("Keep away from the jellyfish.", 286, 22, INK);
    text_centered("Grow big enough and the tide comes in.", 318, 22, INK);
    text_centered("Arrows or WASD swim     P pauses", 368, 20, DIM);
    if len(game.scores.entries) > 0 {
        best = game.scores.entries[0];
        text_centered(f"Best: {best.name}  {best.score}", 400, 20, DIM);
    }
    if blink_on(game.clock) {
        text_centered("Press Enter to start", 448, 30, GOLD);
    }
}

impl draw_paused {
    DrawRectangle(0, 0, int(WIDTH), int(HEIGHT), Color(r=0, g=15, b=30, a=120));
    panel(310.0, 240.0, 340.0, 150.0);
    text_centered("PAUSED", 262, 56, INK);
    text_centered("Press P to resume", 336, 24, DIM);
}

impl draw_naming(game: Game) {
    panel(220.0, 110.0, 520.0, 400.0);
    text_centered("NEW HIGH SCORE!", 136, 44, GOLD);
    text_centered(f"Score {game.score}", 196, 30, INK);
    text_centered("Type your name: three letters", 250, 22, DIM);
    for i in range(NAME_LENGTH) {
        x = 480.0 - 1.5 * 90.0 + i * 90.0 + 10.0;
        box = Rectangle(x=x, y=300.0, width=70.0, height=86.0);
        DrawRectangleRounded(box, 0.15, 6, Color(r=10, g=60, b=90, a=230));
        edge_tint = GOLD if i == len(game.name) and blink_on(game.clock) else DIM;
        DrawRectangleLinesEx(box, 3.0, edge_tint);
        if i < len(game.name) {
            letter = game.name[i];
            text_shadowed(letter, int(x + 35.0) - MeasureText(letter, 60) // 2, 314, 60, INK);
        }
    }
    words = "Letters A to Z";
    if len(game.name) == NAME_LENGTH {
        words = "Press Enter to save";
    } elif len(game.name) > 0 {
        words = "Backspace takes a letter back";
    }
    text_centered(words, 418, 24, GOLD if len(game.name) == NAME_LENGTH else DIM);
}

impl draw_table(scores: Scores, top: int, fresh: int) {
    text_centered("HIGH SCORES", top, 28, GOLD);
    if len(scores.entries) == 0 {
        text_centered("No scores yet", top + 50, 22, DIM);
        return;
    }
    for (i, row) in enumerate(scores.entries) {
        y = top + 44 + i * 34;
        tint = GOLD if i == fresh else INK;
        text_shadowed(f"{i + 1}.", 300, y, 24, tint);
        text_shadowed(row.name, 350, y, 24, tint);
        points = str(row.score);
        text_shadowed(points, 540 - MeasureText(points, 24), y, 24, tint);
        text_shadowed(row.day, 570, y, 24, DIM if i != fresh else tint);
    }
}

impl draw_ending(game: Game) {
    panel(220.0, 60.0, 520.0, 520.0);
    if game.mode == Mode.WON {
        text_centered("YOU WIN!", 84, 60, GOLD);
        text_centered(f"All {LAST_LEVEL} tides cleared", 150, 22, DIM);
    } else {
        text_centered("GAME OVER", 84, 60, INK);
        text_centered(f"You reached level {game.level}", 150, 22, DIM);
    }
    text_centered(f"Score {game.score}", 186, 34, INK);
    draw_table(game.scores, 246, game.new_rank);
    if game.end_time >= END_PAUSE and blink_on(game.clock) {
        text_centered("Press Enter to play again", 528, 26, GOLD);
    }
}
