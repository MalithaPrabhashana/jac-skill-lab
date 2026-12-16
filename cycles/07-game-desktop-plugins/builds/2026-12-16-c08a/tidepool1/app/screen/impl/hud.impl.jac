impl draw_centered(text: str, y: int, size: int, tint: Color) {
    DrawText(text, (int(POOL_W) - MeasureText(text, size)) // 2, y, size, tint);
}

impl draw_panel(y: int, height: int) {
    DrawRectangleRounded(
        Rectangle(x=200, y=y, width=POOL_W - 400.0, height=height), 0.08, 8, SHADE
    );
}

impl draw_hud(game: Game) {
    DrawRectangle(0, 0, int(POOL_W), int(TOP), Color(r=0, g=20, b=40, a=120));
    DrawText(f"Score {game.score}", 16, 12, 24, INK);
    DrawText(f"Level {game.level}/5", int(POOL_W) // 2 - 110, 12, 24, INK);
    goal = game.rules().goal;
    grown = (game.fish.size - START_SIZE) / (goal - START_SIZE);
    bar_x = int(POOL_W) // 2 + 20;
    DrawRectangle(bar_x, 18, 140, 12, Color(r=255, g=255, b=255, a=60));
    DrawRectangle(bar_x, 18, int(140.0 * min(1.0, max(0.0, grown))), 12, GOLD);
    for life in range(game.lives) {
        lx = int(POOL_W) - 34 - life * 34;
        DrawEllipse(lx, 24, 11.0, 7.0, Color(r=255, g=150, b=60, a=255));
        draw_tri(
            Vector2(x=float(lx - 9), y=24.0),
            Vector2(x=float(lx - 17), y=17.0),
            Vector2(x=float(lx - 17), y=31.0),
            Color(r=240, g=110, b=40, a=255),
        );
    }
    if game.tide > 0.0 {
        draw_centered("The tide comes in!", 250, 40, INK);
        draw_centered(f"Level {game.level}", 300, 30, GOLD);
    }
}

impl draw_scores(scores: Scores, y: int, mark: int) {
    draw_centered("HIGH SCORES", y, 24, GOLD);
    if len(scores.entries) == 0 {
        draw_centered("No scores yet", y + 40, 20, MUTED);
        return;
    }
    left = int(POOL_W) // 2 - 170;
    for (i, e) in enumerate(scores.entries) {
        row_y = y + 38 + i * 30;
        tint = GOLD if i == mark else INK;
        DrawText(f"{i + 1}.", left, row_y, 22, tint);
        DrawText(e.name, left + 40, row_y, 22, tint);
        score_text = str(e.score);
        DrawText(score_text, left + 190 - MeasureText(score_text, 22), row_y, 22, tint);
        DrawText(e.date, left + 220, row_y, 20, MUTED if i != mark else GOLD);
    }
}

impl draw_title(arcade: Arcade) {
    draw_centered("TIDEPOOL", 110, 80, INK);
    draw_centered("Eat the falling food to grow. Keep away from the jellyfish.", 205, 20, MUTED);
    draw_centered("Grow big enough and the tide brings the next level.", 232, 20, MUTED);
    draw_centered("Arrows or WASD to swim    P to pause", 270, 20, MUTED);
    if int(arcade.clock * 2.0) % 2 == 0 {
        draw_centered("Press Enter to start", 320, 30, GOLD);
    }
    draw_panel(380, 220);
    draw_scores(arcade.scores, 396, -1);
}

impl draw_paused {
    DrawRectangle(0, 0, int(POOL_W), int(POOL_H), Color(r=0, g=10, b=25, a=120));
    draw_centered("Paused", 260, 56, INK);
    draw_centered("Press P to resume", 330, 24, MUTED);
}

impl draw_naming(arcade: Arcade) {
    DrawRectangle(0, 0, int(POOL_W), int(POOL_H), Color(r=0, g=10, b=25, a=150));
    draw_panel(150, 330);
    draw_centered("New high score!", 180, 44, GOLD);
    draw_centered(f"Score {arcade.game.score}", 240, 28, INK);
    draw_centered("Type your name: 3 letters", 290, 22, MUTED);
    for slot in range(3) {
        sx = int(POOL_W) // 2 - 90 + slot * 64;
        DrawRectangle(sx, 390, 52, 4, INK);
        if slot < len(arcade.name) {
            letter = arcade.name[slot];
            DrawText(letter, sx + (52 - MeasureText(letter, 50)) // 2, 335, 50, INK);
        } elif slot == len(arcade.name) and int(arcade.clock * 3.0) % 2 == 0 {
            DrawRectangle(sx + 22, 340, 8, 44, GOLD);
        }
    }
    if len(arcade.name) == 3 {
        draw_centered("Press Enter to save", 420, 22, GOLD);
    } else {
        draw_centered("Backspace to correct", 420, 22, MUTED);
    }
}

impl draw_ending(arcade: Arcade) {
    DrawRectangle(0, 0, int(POOL_W), int(POOL_H), Color(r=0, g=10, b=25, a=150));
    if arcade.screen == Screen.WON {
        draw_centered("You win!", 80, 64, GOLD);
        draw_centered("The pool is yours: all five tides survived.", 155, 22, MUTED);
    } else {
        draw_centered("Game over", 80, 64, INK);
        draw_centered(f"The jellyfish got you on level {arcade.game.level}.", 155, 22, MUTED);
    }
    draw_centered(f"Score {arcade.game.score}", 200, 36, INK);
    draw_panel(260, 220);
    draw_scores(arcade.scores, 276, arcade.rank);
    if int(arcade.clock * 2.0) % 2 == 0 {
        draw_centered("Press Enter to play again", 520, 28, GOLD);
    }
}

impl draw_frame(arcade: Arcade) {
    if arcade.screen == Screen.TITLE {
        draw_pool(arcade.clock, 1);
        draw_title(arcade);
        return;
    }
    draw_world(arcade.game);
    draw_hud(arcade.game);
    if arcade.screen == Screen.PAUSED {
        draw_paused();
    } elif arcade.screen == Screen.NAMING {
        draw_naming(arcade);
    } elif arcade.screen == Screen.OVER or arcade.screen == Screen.WON {
        draw_ending(arcade);
    }
}
