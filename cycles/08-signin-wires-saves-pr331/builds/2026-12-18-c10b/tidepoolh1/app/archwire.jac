graph layers {
    """What the pool is made of: its size, and the levels of the tide."""
    layer world { world.pool | world.tide; }

    """The rules: the fish, the food, the jellyfish, the scores and the game they make."""
    layer play { play.fish | play.food | play.jelly | play.scores | play.game; }

    """What is drawn: the pool and the creatures, the score over them, and the screens."""
    layer screen { screen.draw | screen.hud | screen.screens; }

    main | front;
}

graph spaces {
    space desktop: native { entry main; }
    space web: wasm { entry main; }
    space front: browser { entry front; }

    app tidepool { run desktop; }
    app site { serve front, web; }
}

graph import {
    edge Terrain: world --> play | screen;
    edge State: play --> screen | main;
    edge Ui: screen --> main;

    world.pool ++> play.fish { POOL_W, POOL_H }
    world.pool ++> play.jelly { POOL_W }
    world.pool ++> play.game { POOL_W, POOL_H }
    world.tide ++> play.game { level_of, last_level }
    world.tide ++> screen.draw { level_of }
    play.fish ++> play.game { Fish }
    play.fish ++> screen.draw { Fish }
    play.food ++> play.game { Food, FOOD_R }
    play.food ++> screen.draw { Food, FOOD_R }
    play.jelly ++> play.game { Jelly, make_jellies, JELLY_R }
    play.jelly ++> screen.draw { Jelly, JELLY_R }
    play.scores ++> play.game { Score, makes_table, add_score, parse_scores, format_scores }
    play.game ++> screen.draw { Game }
    play.game ++> screen.hud { Game }
    play.game ++> screen.screens { Game }
    play.game ++> main { Game, Pad }
    screen.draw ++> main { draw_pool, draw_game }
    screen.hud ++> main { draw_hud }
    screen.screens ++> main { draw_title, draw_name, draw_end }
}
