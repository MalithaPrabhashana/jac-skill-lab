graph layers {
    main | draw | session | game | jelly | fish | scores | disk | pool | front;
}

graph spaces {
    space tidepool: native { entry main; }
    space web: wasm { entry main; }
    space front: browser { entry front; }

    app tidepool { run tidepool; }
    app site { serve front, web; }
}

graph import {
    pool ++> fish { POOL_W, POOL_H, MAX_SPEED, ACCEL, DECEL, DIAGONAL }
    pool ++> game {
        POOL_W,
        POOL_H,
        TIDE_COUNT,
        Rng,
        goal_size,
        food_speed,
        jelly_count,
        jelly_speed,
    }
    pool ++> jelly { POOL_W, Rng }
    pool ++> draw { TIDE_COUNT }
    pool ++> main { POOL_W, POOL_H }
    fish ++> game { Fish, Pad }
    fish ++> draw { Fish }
    fish ++> session { Pad }
    fish ++> main { Pad }
    jelly ++> game { Jelly, spawn_jelly }
    jelly ++> draw { Jelly }
    include jelly ++> session { Jelly }
    game ++> session { Game }
    game ++> draw { Game, Food, FOOD_RADIUS }
    scores ++> session { Score, insert, qualifies }
    scores ++> draw { Score }
    scores ++> main { decode, encode }
    disk ++> main { read_scores, write_scores }
    session ++> draw { Session }
    session ++> main { Session, Press }
    draw ++> main { draw_frame }
}
