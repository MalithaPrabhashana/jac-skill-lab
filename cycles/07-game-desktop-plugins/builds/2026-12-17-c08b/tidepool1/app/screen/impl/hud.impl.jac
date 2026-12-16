glob WHITE: Color = Color(r=255, g=255, b=255, a=235),
     SOFT: Color = Color(r=200, g=230, b=245, a=220),
     GOLD: Color = Color(r=255, g=214, b=90, a=255),
     CORAL: Color = Color(r=255, g=120, b=100, a=255);

impl text_mid(words: str, y: int, size: int, c: Color) {
    DrawText(words, (960 - MeasureText(words, size)) // 2, y, size, c);
}

impl panel(x: int, y: int, w: int, h: int) {
    DrawRectangleRounded(
        Rectangle(x=x, y=y, width=w, height=h), 0.08, 8, Color(r=0, g=25, b=45, a=190)
    );
}

impl draw_screen(game: Game) {
    match game.phase {
        case Phase.TITLE:
            draw_title(game);
        case Phase.PLAYING:
            draw_hud(game);
        case Phase.PAUSED:
            draw_hud(game);
            draw_paused();
        case Phase.NAMING:
            draw_hud(game);
            draw_naming(game);
        case _:
            draw_hud(game);
            draw_end(game);
    }
}

impl draw_hud(game: Game) {
    DrawRectangle(0, 0, 960, 44, Color(r=0, g=20, b=40, a=90));
    DrawText(f"SCORE {game.score}", 16, 12, 24, WHITE);
    text_mid(f"LEVEL {game.level}", 12, 24, WHITE);
    DrawText("LIVES", 790, 12, 24, WHITE);
    for i in range(START_LIVES) {
        lit = i < game.lives;
        DrawRectangle(874 + i * 26, 14, 18, 18, CORAL if lit else Color(r=255, g=255, b=255, a=50));
    }
    goal = tune_for(game.level).grow_to;
    filled = (game.fish.size - START_SIZE) / (goal - START_SIZE);
    filled = max(0.0, min(1.0, filled));
    DrawText("GROW", 196, 16, 16, SOFT);
    DrawRectangleLines(246, 16, 160, 14, WHITE);
    DrawRectangle(248, 18, int(156 * filled), 10, Color(r=140, g=230, b=120, a=255));
    if game.tide > 0.0 and game.phase == Phase.PLAYING {
        text_mid("THE TIDE COMES IN", 250, 48, WHITE);
        text_mid(f"LEVEL {game.level}", 310, 32, WHITE);
    }
}

impl draw_title(game: Game) {
    panel(240, 70, 480, 500);
    text_mid("TIDEPOOL", 100, 64, GOLD);
    text_mid("eat the food, grow, dodge the jellyfish", 180, 20, SOFT);
    if int(game.shown * 2.0) % 2 == 0 {
        text_mid("press Enter to start", 225, 28, WHITE);
    }
    text_mid("arrows or WASD swim    P pauses", 270, 18, SOFT);
    draw_board(game.board, -1, 315);
}

impl draw_paused {
    panel(330, 240, 300, 140);
    text_mid("PAUSED", 270, 48, WHITE);
    text_mid("press P to swim on", 330, 20, SOFT);
}

impl draw_naming(game: Game) {
    panel(260, 150, 440, 300);
    text_mid("NEW HIGH SCORE!", 180, 40, GOLD);
    text_mid(f"{game.score}", 235, 36, WHITE);
    text_mid("type your name", 290, 20, SOFT);
    for i in range(NAME_LENGTH) {
        x = 480 - 75 + i * 55;
        letter = game.name[i] if i < len(game.name) else "";
        DrawRectangle(x, 380, 40, 4, WHITE);
        if letter {
            DrawText(letter, x + (40 - MeasureText(letter, 44)) // 2, 330, 44, WHITE);
        } elif i == len(game.name) and int(game.shown * 3.0) % 2 == 0 {
            DrawRectangle(x + 18, 340, 4, 34, SOFT);
        }
    }
    text_mid("Enter to keep it", 405, 18, SOFT);
}

impl draw_end(game: Game) {
    panel(240, 90, 480, 460);
    if game.phase == Phase.WON {
        text_mid("YOU WIN!", 115, 56, GOLD);
        text_mid("the biggest fish in the pool", 178, 20, SOFT);
    } else {
        text_mid("GAME OVER", 115, 56, CORAL);
        text_mid(f"you reached level {game.level}", 178, 20, SOFT);
    }
    text_mid(f"SCORE {game.score}", 215, 32, WHITE);
    draw_board(game.board, game.rank, 270);
    text_mid("press Enter for the title", 505, 20, WHITE);
}

impl draw_board(board: Board, rank: int, top: int) {
    text_mid("HIGH SCORES", top, 24, GOLD);
    if not board.entries {
        text_mid("none yet: be the first", top + 50, 20, SOFT);
        return;
    }
    for (i, e) in enumerate(board.entries) {
        y = top + 38 + i * 36;
        c = GOLD if i == rank else WHITE;
        DrawText(f"{i + 1}.", 300, y, 24, c);
        DrawText(e.name, 340, y, 24, c);
        score = f"{e.score}";
        DrawText(score, 520 - MeasureText(score, 24), y, 24, c);
        DrawText(e.day, 545, y + 4, 18, SOFT if i != rank else GOLD);
    }
}
