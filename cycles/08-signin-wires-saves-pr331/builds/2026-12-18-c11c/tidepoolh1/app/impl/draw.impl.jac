impl draw_frame(session: Session) {
    BeginDrawing();
    if session.screen == "title" {
        ClearBackground(WATERS[0]);
        draw_title(session);
    } elif session.screen == "end" {
        ClearBackground(WATERS[session.game.level - 1]);
        draw_end(session);
    } else {
        draw_game(session.game);
        if session.screen == "paused" {
            DrawRectangle(0, 0, 960, 640, SHADE);
            centre("Paused", 250, 64, WHITE);
            centre("press P to go on", 340, 26, LIGHT);
        }
        if session.screen == "name" {
            DrawRectangle(0, 0, 960, 640, SHADE);
            centre("New high score!", 170, 56, WHITE);
            centre(f"{session.game.score} points", 240, 36, WHITE);
            centre("type three letters, then press Enter", 300, 24, LIGHT);
            centre((session.initials + "___")[:3], 360, 72, WHITE);
        }
    }
    EndDrawing();
}

impl draw_title(session: Session) {
    centre("TIDEPOOL", 150, 96, WHITE);
    centre("press Enter to start", 290, 32, WHITE);
    centre("arrow keys or WASD to swim, P to pause", 340, 22, LIGHT);
    draw_table(session.table, 420);
}

impl draw_end(session: Session) {
    title = "You win" if session.ending == "won" else "Game over";
    centre(title, 110, 72, WHITE);
    centre(f"score {session.game.score}", 200, 36, WHITE);
    centre("High scores", 270, 30, LIGHT);
    draw_table(session.table, 315);
    centre("press Enter for the title", 580, 24, LIGHT);
}

impl draw_table(table: list[Score], top: int) {
    if len(table) == 0 {
        centre("no scores yet", top, 26, LIGHT);
    }
    for i = 0 while i < len(table) with i += 1 {
        row = table[i];
        centre(f"{i + 1}.  {row.name}   {row.points}   {row.when}", top + i * 38, 28, WHITE);
    }
}

impl centre(text: str, y: int, size: int, colour: Color) {
    x = (960 - MeasureText(text, size)) // 2;
    DrawText(text, x, y, size, colour);
}

impl draw_game(game: Game) {
    ClearBackground(WATERS[game.level - 1]);
    for food in game.foods {
        draw_food(food);
    }
    for jelly in game.jellies {
        draw_jelly(jelly);
    }
    if game.fish_visible() {
        draw_fish(game.fish);
    }
    draw_status(game);
}

impl draw_status(game: Game) {
    DrawText(f"score {game.score}", 16, 12, 24, WHITE);
    DrawText(f"tide {game.level} of {TIDE_COUNT}", 380, 12, 24, WHITE);
    for i = 0 while i < game.lives with i += 1 {
        DrawCircle(900 + i * 22, 24, 8.0, JELLY_COLOUR);
    }
    if game.tide_timer > 0.0 {
        centre("The tide comes in", 290, 40, WHITE);
    }
}

impl draw_food(food: Food) {
    DrawCircle(int(food.x), int(food.y), FOOD_RADIUS, PEARL);
}

impl draw_jelly(jelly: Jelly) {
    cx = int(jelly.x);
    cy = int(jelly.y);
    DrawEllipse(cx, cy, jelly.radius, jelly.radius * 0.8, JELLY_COLOUR);
    for i = 0 while i < 3 with i += 1 {
        dx = (i - 1) * jelly.radius * 0.6;
        DrawLineV(
            Vector2(x=jelly.x + dx, y=jelly.y + jelly.radius * 0.5),
            Vector2(x=jelly.x + dx * 1.3, y=jelly.y + jelly.radius * 2.2),
            JELLY_COLOUR,
        );
    }
}

impl draw_fish(fish: Fish) {
    cx = int(fish.x);
    cy = int(fish.y);
    s = fish.size;
    DrawEllipse(int(fish.x - fish.facing * s * 1.7), cy, s * 0.8, s * 0.9, FIN);
    DrawEllipse(cx, cy, s * 1.4, s * 0.8, BODY);
    DrawCircle(int(fish.x + fish.facing * s * 0.7), int(fish.y - s * 0.2), s * 0.22, WHITE);
    DrawCircle(int(fish.x + fish.facing * s * 0.75), int(fish.y - s * 0.2), s * 0.1, BLACK);
}
