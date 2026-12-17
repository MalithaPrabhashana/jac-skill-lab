impl draw_centered(text: str, y: int, size: int, colour: Color) {
    DrawText(text, (int(WIDTH) - MeasureText(text, size)) // 2, y, size, colour);
}

impl draw_jelly(jelly: Jelly) {
    pale = Color(r=240, g=170, b=230, a=220);
    DrawCircleV(Vector2(x=jelly.x, y=jelly.y), jelly.radius, pale);
    for k in range(-1, 2) {
        DrawLineV(
            Vector2(x=jelly.x + float(k) * 6.0, y=jelly.y + jelly.radius * 0.6),
            Vector2(x=jelly.x + float(k) * 6.0 + 3.0, y=jelly.y + jelly.radius * 1.9),
            pale,
        );
    }
}

impl draw_board(board: HighScores, top: int) {
    draw_centered("HIGH SCORES", top, 30, GOLD_COLOUR);
    if len(board.entries) == 0 {
        draw_centered("no scores yet", top + 44, 26, RAYWHITE);
    }
    for (i, row) in enumerate(board.entries) {
        draw_centered(
            f"{i + 1}.  {row.name}   {row.points}   {row.day}", top + 44 + i * 34, 26, RAYWHITE
        );
    }
}

impl draw_pool(game: Game) {
    tide = tide_for(game.level);
    ClearBackground(Color(r=tide.water_r, g=tide.water_g, b=tide.water_b, a=255));
    for piece in game.food {
        DrawCircleV(Vector2(x=piece.x, y=piece.y), piece.radius, Color(r=150, g=220, b=90, a=255));
    }
    for jelly in game.jellies {
        draw_jelly(jelly);
    }
    if game.fish_visible() {
        fish = game.fish;
        body = Color(r=255, g=150, b=60, a=255);
        DrawCircleV(Vector2(x=fish.x, y=fish.y), fish.size, body);
        DrawTriangle(
            Vector2(x=fish.x - fish.size * 0.6, y=fish.y),
            Vector2(x=fish.x - fish.size * 1.8, y=fish.y - fish.size * 0.8),
            Vector2(x=fish.x - fish.size * 1.8, y=fish.y + fish.size * 0.8),
            body,
        );
    }
    DrawText(f"Score {game.score}", 16, 16, 24, RAYWHITE);
    DrawText(f"Lives {game.lives}", 16, 48, 24, RAYWHITE);
    DrawText(f"Level {game.level}", int(WIDTH) - 160, 16, 24, RAYWHITE);
    if game.banner > 0.0 {
        draw_centered(f"Level {game.level}: the tide comes in", 290, 36, RAYWHITE);
    }
    if game.phase == "paused" {
        DrawRectangle(0, 0, int(WIDTH), int(HEIGHT), Color(r=0, g=0, b=0, a=120));
        draw_centered("PAUSED", 280, 60, RAYWHITE);
        draw_centered("press P to carry on", 360, 26, RAYWHITE);
    }
}

impl draw_title(board: HighScores) {
    ClearBackground(Color(r=28, g=110, b=140, a=255));
    draw_centered("TIDEPOOL", 90, 90, GOLD_COLOUR);
    draw_centered("press Enter to start", 230, 32, RAYWHITE);
    draw_centered("arrows or WASD to swim, P to pause", 280, 24, RAYWHITE);
    draw_board(board, 350);
}

impl draw_end(title: str, game: Game) {
    ClearBackground(SHADE_COLOUR);
    draw_centered(title, 80, 80, GOLD_COLOUR);
    draw_centered(f"Score {game.score}   Level {game.level}", 190, 34, RAYWHITE);
    draw_board(game.board, 260);
    draw_centered("press Enter for the title", 580, 26, RAYWHITE);
}

impl draw_entering(game: Game) {
    ClearBackground(SHADE_COLOUR);
    draw_centered("NEW HIGH SCORE!", 80, 70, GOLD_COLOUR);
    draw_centered(f"Score {game.score}", 190, 34, RAYWHITE);
    draw_centered("type 3 letters for your name", 250, 28, RAYWHITE);
    shown = "";
    for k in range(3) {
        shown += (game.name[k] if k < len(game.name) else "_") + " ";
    }
    draw_centered(shown, 320, 60, GOLD_COLOUR);
    draw_centered("press Enter to save", 430, 28, RAYWHITE);
}

impl draw_frame(game: Game) {
    BeginDrawing();
    if game.phase == "title" {
        draw_title(game.board);
    } elif game.phase == "over" {
        draw_end("GAME OVER", game);
    } elif game.phase == "won" {
        draw_end("YOU WIN", game);
    } elif game.phase == "entering" {
        draw_entering(game);
    } else {
        draw_pool(game);
    }
    EndDrawing();
}
