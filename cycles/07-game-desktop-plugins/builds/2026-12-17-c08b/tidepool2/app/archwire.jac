graph layers {
    """The rules: the fish, what drifts in the pool, the levels, the high scores and the game's state."""
    layer play { play.fish | play.food | play.jelly | play.level | play.scores | play.game; }

    """The window: the pool and its creatures drawn, the words over it, the keys read and the loop run."""
    layer screen { screen.draw | screen.hud | main; }

    front;
}

graph spaces {
    space desktop: native { entry main; }
    space web: wasm { entry main; }

    app game { run desktop; }
    space front: browser { entry front; }

    app page { serve front, web; }
}

graph import {
    edge State: play --> screen;

    play.fish ++> play.game { Fish, Pad, POOL_W, POOL_H, SURFACE }
    play.fish ++> play.food { Fish, POOL_H }
    play.fish ++> play.jelly { Fish, POOL_W }
    play.food ++> play.game { Food, FOOD_RADIUS, GROWTH }
    play.jelly ++> play.game { Jelly, OFFSTAGE }
    play.level ++> play.game { Level, Tint, LEVELS, level_of }
    play.scores ++> play.game { HighScores, ScoreEntry, NAME_LEN, clean_name, today }
    include play.fish ++> play.game { START_RADIUS, MAX_SPEED }

    play.fish ++> screen.draw { Fish, POOL_W, POOL_H, SURFACE }
    play.food ++> screen.draw { Food }
    play.jelly ++> screen.draw { Jelly }
    play.level ++> screen.draw { Tint }
    play.fish ++> screen.hud { POOL_W, POOL_H, START_RADIUS }
    play.level ++> screen.hud { LEVELS }
    play.scores ++> screen.hud { NAME_LEN, KEEP, today }
    play.game ++> screen.hud { Game, Phase, TIDE_TIME }
    play.fish ++> main { Pad }
    play.scores ++> main { load_scores }
    play.game ++> main { Game }

    screen.draw ++> screen.hud { tri, shade }
    screen.draw ++> main { draw_pool, draw_fish, draw_food, draw_jelly, tint_color }
    screen.hud ++> main { draw_screens }
}
