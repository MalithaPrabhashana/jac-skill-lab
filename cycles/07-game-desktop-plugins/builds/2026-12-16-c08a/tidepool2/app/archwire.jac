graph layers {
    """The rules of the game: the pool, the fish and the game's state, with no window."""
    layer play { play.pool | play.fish | play.critters | play.levels | play.scores | play.game; }

    """The window: the pool and its creatures drawn, and main, which reads the keys and runs the loop."""
    layer screen { screen.draw | screen.hud | screen.panels | main; }

    front;
}

graph spaces {
    space desktop: native { entry main; }
    space web: wasm { entry main; }
    space front: browser { entry front; }

    app tidepool { run desktop; }
    app page { serve front, web; }
}

graph import {
    edge Rules: play --> screen;

    play.pool ++> [
        play.game { WIDTH, SURFACE, FLOOR },
        screen.draw { WIDTH, HEIGHT, SURFACE, FLOOR },
        screen.hud { WIDTH, SURFACE },
        screen.panels { WIDTH, HEIGHT },
        main { WIDTH, HEIGHT },
    ]
    play.fish ++> [
        play.game { Fish, START_RADIUS },
        play.critters | screen.draw { Fish },
    ]
    play.critters ++> play.game | screen.draw { Food, Jelly }
    play.levels ++> [
        play.game { level_spec, GROW, GOAL_RADIUS, LAST_LEVEL },
        screen.hud | screen.panels { LAST_LEVEL },
    ]
    play.game ++> [
        main { Game, Pad, Mode, TIDE_TIME },
        screen.hud { Game, Mode, START_LIVES },
        screen.panels { Game, Mode, END_PAUSE, NAME_LENGTH },
    ]
    screen.draw ++> [
        main { draw_water, draw_floor, draw_fish, draw_food, draw_jelly, draw_tide },
        screen.hud { triangle },
    ]
    screen.hud ++> [
        main { draw_hud, draw_banner },
        screen.panels { text_centered, text_shadowed },
    ]
    screen.panels ++> main { draw_title, draw_paused, draw_naming, draw_ending }
    play.scores ++> [
        play.game { Scores, Entry },
        screen.panels { Scores },
        main { scores_path, load_scores, save_scores },
    ]

    include play.scores ++> play.game { TABLE_SIZE }
    include play.fish ++> play.game { MAX_SPEED }
}
