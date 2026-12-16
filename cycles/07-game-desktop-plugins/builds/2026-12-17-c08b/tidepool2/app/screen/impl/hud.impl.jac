impl say(text: str, cx: float, y: float, size: int, ink: Color) {
    w = MeasureText(text, size);
    DrawText(text, int(cx - w / 2.0), int(y), size, ink);
}

impl panel(x: float, y: float, w: float, h: float) {
    box = Rectangle(x=x, y=y, width=w, height=h);
    DrawRectangleRounded(box, 0.12, 8, PANEL);
    DrawRectangleRoundedLinesEx(box, 0.12, 8, 2.0, Color(r=120, g=200, b=230, a=160));
}

impl draw_life(x: float, y: float) {
    body = Color(r=255, g=150, b=40, a=255);
    tri(x - 7.0, y, x - 15.0, y - 6.0, x - 15.0, y + 6.0, shade(body, 0.85));
    DrawEllipse(int(x), int(y), 10.0, 7.0, body);
    DrawEllipse(int(x + 4.0), int(y - 2.0), 2.0, 2.0, Color(r=20, g=20, b=30, a=255));
}

impl draw_hud(game: Game) {
    DrawText(f"SCORE {game.score}", 18, 14, 22, WHITE_INK);
    say(f"LEVEL {game.level_no} / {len(LEVELS)}", POOL_W / 2.0, 8.0, 18, WHITE_INK);
    goal = game.level().goal_radius;
    grown = (game.fish.radius - START_RADIUS) / (goal - START_RADIUS);
    if game.phase == Phase.TIDE {
        grown = 1.0;
    }
    grown = max(0.0, min(1.0, grown));
    bar_x = POOL_W / 2.0 - 90.0;
    DrawRectangle(int(bar_x), 30, 180, 8, Color(r=255, g=255, b=255, a=50));
    DrawRectangle(int(bar_x), 30, int(180.0 * grown), 8, GOLD_INK);
    DrawText("LIVES", int(POOL_W) - 190, 14, 22, WHITE_INK);
    for i in range(game.lives) {
        draw_life(POOL_W - 90.0 + i * 30.0, 25.0);
    }
}

impl draw_board(game: Game, cx: float, y: float) {
    say("HIGH SCORES", cx, y, 24, GOLD_INK);
    rows = game.scores.entries;
    if not rows and not game.naming {
        say("none yet - be the first!", cx, y + 40.0, 20, SOFT_INK);
        return;
    }
    shown: list[tuple[str, int, str, bool]] = [(e.name, e.score, e.day, False) for e in rows];
    if game.naming {
        typed = (game.name + "___")[:NAME_LEN];
        at = len(shown);
        for (i, e) in enumerate(rows) {
            if game.score > e.score {
                at = i;
                break;
            }
        }
        shown.insert(at, (typed, game.score, today(), True));
        shown = shown[:KEEP];
    } elif game.rank >= 0 {
        (n, s, d, _) = shown[game.rank];
        shown[game.rank] = (n, s, d, True);
    }
    for (i, (name, points, day, mine)) in enumerate(shown) {
        ink = GOLD_INK if mine else WHITE_INK;
        row_y = int(y + 40.0 + i * 30.0);
        DrawText(f"{i + 1}.", int(cx - 190.0), row_y, 22, ink);
        DrawText(name, int(cx - 150.0), row_y, 22, ink);
        points_text = str(points);
        DrawText(points_text, int(cx + 30.0) - MeasureText(points_text, 22), row_y, 22, ink);
        DrawText(day, int(cx + 60.0), row_y, 20, ink);
    }
}

impl draw_title(game: Game) {
    panel(200.0, 110.0, 560.0, 440.0);
    bob = sin(game.clock * 2.0) * 6.0;
    say("TIDEPOOL", POOL_W / 2.0, 140.0 + bob, 72, GOLD_INK);
    say("eat, grow, and dodge the jellyfish", POOL_W / 2.0, 222.0, 20, SOFT_INK);
    say("arrows / WASD swim     P pauses", POOL_W / 2.0, 256.0, 20, SOFT_INK);
    if int(game.clock * 2.0) % 2 == 0 {
        say("press Enter to start", POOL_W / 2.0, 300.0, 28, WHITE_INK);
    }
    draw_board(game, POOL_W / 2.0, 350.0);
}

impl draw_paused {
    DrawRectangle(0, 0, int(POOL_W), int(POOL_H), Color(r=0, g=10, b=20, a=140));
    panel(330.0, 250.0, 300.0, 130.0);
    say("PAUSED", POOL_W / 2.0, 272.0, 44, WHITE_INK);
    say("press P to resume", POOL_W / 2.0, 330.0, 20, SOFT_INK);
}

impl draw_tide(game: Game) {
    lift = (1.0 - game.tide_left / TIDE_TIME) * POOL_H;
    DrawRectangle(0, int(POOL_H - lift), int(POOL_W), int(lift), Color(r=255, g=255, b=255, a=30));
    panel(250.0, 230.0, 460.0, 130.0);
    say("THE TIDE COMES IN!", POOL_W / 2.0, 252.0, 36, GOLD_INK);
    say(f"level {game.level_no + 1} is next", POOL_W / 2.0, 306.0, 22, WHITE_INK);
}

impl draw_end(game: Game) {
    DrawRectangle(0, 0, int(POOL_W), int(POOL_H), Color(r=0, g=10, b=20, a=120));
    panel(200.0, 70.0, 560.0, 500.0);
    if game.phase == Phase.WON {
        say("YOU WIN!", POOL_W / 2.0, 92.0, 60, GOLD_INK);
        say("the whole tide pool is yours", POOL_W / 2.0, 156.0, 20, SOFT_INK);
    } else {
        say("GAME OVER", POOL_W / 2.0, 92.0, 60, Color(r=255, g=120, b=140, a=255));
        say("the jellyfish got you", POOL_W / 2.0, 156.0, 20, SOFT_INK);
    }
    say(f"SCORE {game.score}", POOL_W / 2.0, 190.0, 36, WHITE_INK);
    draw_board(game, POOL_W / 2.0, 245.0);
    if game.naming {
        say("New high score! Type your 3 letters", POOL_W / 2.0, 460.0, 22, GOLD_INK);
        hint = "then press Enter" if len(game.name) == NAME_LEN else "Backspace to fix a letter";
        say(hint, POOL_W / 2.0, 492.0, 20, SOFT_INK);
    } elif int(game.clock * 2.0) % 2 == 0 {
        say("press Enter to play again", POOL_W / 2.0, 480.0, 26, WHITE_INK);
    }
}

impl draw_screens(game: Game) {
    if game.phase == Phase.TITLE {
        draw_title(game);
        return;
    }
    draw_hud(game);
    if game.phase == Phase.PAUSED {
        draw_paused();
    } elif game.phase == Phase.TIDE {
        draw_tide(game);
    } elif game.is_over() {
        draw_end(game);
    }
}
