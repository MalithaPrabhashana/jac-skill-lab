graph layers {
    front;

    """The pool's size, the helper that keeps things inside it, and the tides' levels."""
    layer world { world.pool | world.tide; }

    """The rules: the fish, the food, the jellyfish, the scores, the keys and the game that steps them. No window here."""
    layer play {
        play.pad | play.rng | play.food | play.jelly | play.fish | play.scores | play.game;
    }

    """The window: drawing, the saved scores, and main, which reads the keys and runs the loop."""
    layer screen { screen.draw | screen.saves | main; }
}

graph spaces {
    space desktop: native { entry main; }
    space web: wasm { entry main; }
    space front: browser { entry front; }

    app tidepool { run desktop; }
    app page { serve front, web; }
}

graph import {
    edge World: world --> play;
    edge Play: play --> screen;
    edge Shows: world --> screen;

    world.pool ++> play.fish { WIDTH, HEIGHT, keep }
    world.pool ++> play.jelly { WIDTH }
    world.pool ++> play.game { WIDTH, HEIGHT }
    world.tide ++> play.game { tide_for, LAST_LEVEL }
    world.tide ++> screen.draw { tide_for }
    world.pool ++> screen.draw { WIDTH, HEIGHT }
    play.food ++> play.game { Food, FOOD_RADIUS }
    play.jelly ++> play.game { Jelly }
    play.jelly ++> screen.draw { Jelly }
    play.pad ++> play.game { Pad }
    play.rng ++> play.game { Rng }
    play.fish ++> play.game { Fish, START_SIZE }
    play.scores ++> play.game { HighScores }
    include play.scores ++> play.game { BOARD_SIZE }
    play.scores ++> screen.draw { HighScores }
    play.scores ++> screen.saves { HighScores, decode }
    play.game ++> main { Game, Pad }
    play.game ++> screen.draw { Game }
    world.pool ++> main { WIDTH, HEIGHT }
    screen.draw ++> main { draw_frame }
    screen.saves ++> main { load_board, save_board }
}
