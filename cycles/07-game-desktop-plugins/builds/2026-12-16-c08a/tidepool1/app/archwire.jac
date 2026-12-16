graph layers {
    """The rules: the fish, what drifts in the pool, the game, the screens' flow and the high scores."""
    layer play { play.fish | play.pool | play.game | play.scores | play.arcade; }

    """The window's drawing: the pool and what swims in it, and the text and screens over it."""
    layer screen { screen.draw | screen.hud; }

    main | front;
}

graph spaces {
    space desktop: native { entry main; }
    space web: wasm { entry main; }
    space front: browser { entry front; }

    app game { run desktop; }
    app page { serve front, web; }
}

graph import {
    edge Rules: play --> screen | main;
    edge Shown: screen --> main;

    play.fish ++> play.game { Fish, Pad, POOL_W, POOL_H, TOP, START_SIZE }
    play.fish ++> play.pool { POOL_W, POOL_H }
    play.fish ++> play.arcade { Pad }
    play.fish ++> screen.draw { Fish, POOL_W, POOL_H, TOP }
    play.fish ++> screen.hud { POOL_W, POOL_H, TOP, START_SIZE }
    play.fish ++> main { Pad }
    play.pool ++> play.game | screen.draw { Food, Jelly }
    play.game ++> play.arcade { Game, Phase }
    include play.pool ++> play.arcade { Food, Jelly }
    include play.scores ++> play.arcade { Entry }
    play.game ++> screen.draw | screen.hud { Game }
    play.scores ++> play.arcade | screen.hud { Scores }
    play.scores ++> main { Scores, scores_path }
    play.arcade ++> screen.hud { Arcade, Screen }
    play.arcade ++> main { Arcade }
    screen.draw ++> screen.hud { draw_pool, draw_world, draw_tri }
    screen.hud ++> main { draw_frame }
}
