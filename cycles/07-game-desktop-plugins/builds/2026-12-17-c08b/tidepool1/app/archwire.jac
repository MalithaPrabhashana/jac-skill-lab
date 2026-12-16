graph layers {
    """The rules: fish, food, jellyfish, levels, scores and the game's state; nothing here imports raylib."""
    layer rules { rules.tune | rules.fish | rules.critters | rules.scores | rules.game; }

    """The window's drawing: the pool and what swims in it, the HUD and the screens."""
    layer screen { screen.draw | screen.hud; }

    main | front;
}

graph spaces {
    space desktop: native { entry main; }
    space web: wasm { entry main; }
    space front: browser { entry front; }

    app tidepool { run desktop; }
    app page { serve front, web; }
}

graph import {
    edge Rules: rules --> screen | main;
    edge Screen: screen --> main;

    rules.tune ++> rules.fish { POOL_W, FLOOR, SURFACE }
    rules.tune ++> rules.critters { POOL_W }
    rules.tune ++> rules.game {
        POOL_W,
        FLOOR,
        LAST_LEVEL,
        START_SIZE,
        START_LIVES,
        GUARD_TIME,
        Tune,
        tune_for,
    }
    rules.tune ++> screen.draw { POOL_W, POOL_H, FLOOR }
    rules.tune ++> screen.hud { START_SIZE, START_LIVES, tune_for }
    rules.fish ++> rules.game { Fish, Pad }
    rules.fish ++> main { Pad }
    rules.fish ++> screen.draw { Fish }
    rules.critters ++> rules.game { Food, Jelly, Chance }
    rules.critters ++> screen.draw { Food, Jelly }
    rules.scores ++> rules.game { Board, Entry, save_board, today }
    rules.scores ++> main { load_board, scores_path }
    rules.scores ++> screen.hud { Board }
    rules.game ++> main { Game }
    rules.game ++> screen.draw { Game, Phase }
    rules.game ++> screen.hud { Game, Phase, NAME_LENGTH }
    include rules.scores ++> rules.game { load_board }
    screen.draw ++> main { draw_game }
    screen.hud ++> main { draw_screen }
}
