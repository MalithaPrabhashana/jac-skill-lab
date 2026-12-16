impl typed_letters -> str {
    letters = "";
    code = GetCharPressed();
    while code > 0 {
        if code < 128 {
            letters += chr(code);
        }
        code = GetCharPressed();
    }
    return letters;
}

impl read_pad -> Pad {
    return Pad(
        up=IsKeyDown(KEY_UP) or IsKeyDown(KEY_W),
        down=IsKeyDown(KEY_DOWN) or IsKeyDown(KEY_S),
        left=IsKeyDown(KEY_LEFT) or IsKeyDown(KEY_A),
        right=IsKeyDown(KEY_RIGHT) or IsKeyDown(KEY_D),
        start=IsKeyPressed(KEY_ENTER) or IsKeyPressed(KEY_KP_ENTER),
        pause=IsKeyPressed(KEY_P),
        erase=IsKeyPressed(KEY_BACKSPACE),
        letters=typed_letters(),
    );
}

impl draw_frame(game: Game) {
    draw_water(game.level, game.clock);
    if game.mode == Mode.TIDE {
        draw_tide(game.level + 1, 1.0 - game.tide_left / TIDE_TIME, game.clock);
    }
    draw_floor(game.clock);
    for food in game.foods {
        draw_food(food);
    }
    for jelly in game.jellies {
        draw_jelly(jelly);
    }
    if game.mode == Mode.TITLE {
        draw_title(game);
        return;
    }
    draw_fish(game.fish, game.clock, game.fish.shown());
    draw_hud(game);
    if game.mode == Mode.TIDE {
        draw_banner(game);
    } elif game.mode == Mode.PAUSED {
        draw_paused();
    } elif game.mode == Mode.NAMING {
        draw_naming(game);
    } elif game.mode == Mode.OVER or game.mode == Mode.WON {
        draw_ending(game);
    }
}
