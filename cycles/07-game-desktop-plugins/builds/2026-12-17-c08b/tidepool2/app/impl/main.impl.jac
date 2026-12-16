impl read_pad -> Pad {
    typed = "";
    code = GetCharPressed();
    while code > 0 {
        if code < 128 {
            typed += chr(code);
        }
        code = GetCharPressed();
    }
    return Pad(
        up=IsKeyDown(KEY_UP) or IsKeyDown(KEY_W),
        down=IsKeyDown(KEY_DOWN) or IsKeyDown(KEY_S),
        left=IsKeyDown(KEY_LEFT) or IsKeyDown(KEY_A),
        right=IsKeyDown(KEY_RIGHT) or IsKeyDown(KEY_D),
        start=IsKeyPressed(KEY_ENTER) or IsKeyPressed(KEY_KP_ENTER),
        pause=IsKeyPressed(KEY_P),
        erase=IsKeyPressed(KEY_BACKSPACE),
        typed=typed,
    );
}

impl scores_path -> str {
    named = os.environ.get("TIDEPOOL_SCORES", "");
    if named {
        return named;
    }
    home = os.environ.get("HOME", "");
    if home and os.path.isdir(home) {
        return os.path.join(home, ".tidepool_scores.json");
    }
    return "tidepool_scores.json";
}

impl draw_frame(game: Game) {
    draw_pool(tint_color(game.water()), game.clock);
    for food in game.foods {
        draw_food(food);
    }
    for jelly in game.jellies {
        draw_jelly(jelly, game.clock);
    }
    draw_fish(game.fish);
    draw_screens(game);
}
