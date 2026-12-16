test "eating food grows the fish and scores" {
    g = Game(rng=Random(1));
    g.foods.append(Food(x=g.fish.x, y=g.fish.y, speed=0.0));
    g.food_timer = 10.0;
    g.advance(Pad(), 1.0 / 60.0);
    assert g.foods == [];
    assert g.fish.size == 15.0;
    assert g.score == 10;
}

test "a jellyfish costs a life, then the fish is safe for two seconds" {
    g = Game(rng=Random(2));
    g.jellies = [Jelly(x=g.fish.x, base_y=g.fish.y, vx=0.0, amplitude=0.0)];
    g.advance(Pad(), 1.0 / 60.0);
    assert g.lives == 2;
    assert g.safe > 1.9;
    g.advance(Pad(), 1.0 / 60.0);
    assert g.lives == 2;
    for _ in range(130) {
        g.advance(Pad(), 1.0 / 60.0);
    }
    assert g.lives == 1;
}

test "growing to the goal starts the next level" {
    g = Game(rng=Random(3));
    g.fish.size = g.rules().goal - 0.5;
    g.foods = [Food(x=g.fish.x, y=g.fish.y, speed=0.0)];
    g.jellies = [];
    g.advance(Pad(), 1.0 / 60.0);
    assert g.level == 2;
    assert g.fish.size == 14.0;
    assert len(g.jellies) == 3;
    assert g.tide > 0.0;
}

test "after level five the player wins" {
    g = Game(rng=Random(4));
    g.start_level(5);
    g.fish.size = 37.5;
    g.foods = [Food(x=g.fish.x, y=g.fish.y, speed=0.0)];
    g.jellies = [];
    g.safe = 1.0;
    g.advance(Pad(), 1.0 / 60.0);
    assert g.phase == Phase.WON;
}

test "the third sting ends the game" {
    g = Game(rng=Random(5));
    g.lives = 1;
    g.jellies = [Jelly(x=g.fish.x, base_y=g.fish.y, vx=0.0, amplitude=0.0)];
    g.advance(Pad(), 1.0 / 60.0);
    assert g.lives == 0;
    assert g.phase == Phase.OVER;
}

test "food drops at random places across the pool" {
    g = Game(rng=Random(6));
    g.jellies = [];
    for _ in range(600) {
        g.advance(Pad(), 1.0 / 60.0);
    }
    assert len(g.foods) > 3;
    xs = [food.x for food in g.foods];
    assert all([30.0 <= x and x <= POOL_W - 30.0 for x in xs]);
    assert len(set(xs)) == len(xs);
}

test "food that reaches the bottom uneaten is gone" {
    g = Game(rng=Random(7));
    g.jellies = [];
    g.food_timer = 100.0;
    g.foods = [Food(x=50.0, y=POOL_H - 2.0, speed=200.0)];
    g.fish.x = 800.0;
    g.advance(Pad(), 0.1);
    assert g.foods == [];
    assert g.score == 0;
}

test "a shrimp is worth more than a pellet, and points grow with the level" {
    g = Game(rng=Random(8));
    g.jellies = [];
    g.start_level(3);
    g.jellies = [];
    g.food_timer = 100.0;
    g.foods = [Food(x=g.fish.x, y=g.fish.y, speed=0.0, radius=8.0, growth=2.0, points=25)];
    g.advance(Pad(), 1.0 / 60.0);
    assert g.score == 75;
    assert g.fish.size == 16.0;
}

test "each level is harder than the last" {
    for i in range(1, len(LEVELS)) {
        (easier, harder) = (LEVELS[i - 1], LEVELS[i]);
        assert harder.food_speed > easier.food_speed;
        assert harder.jellies > easier.jellies;
        assert harder.jelly_speed > easier.jelly_speed;
        assert harder.food_every < easier.food_every;
    }
    assert len(LEVELS) == 5;
}

test "a jellyfish that leaves is replaced, so the count holds" {
    g = Game(rng=Random(9));
    g.jellies[0].x = POOL_W + 500.0;
    g.jellies[0].vx = 10.0;
    g.advance(Pad(), 1.0 / 60.0);
    assert len(g.jellies) == 2;
    assert not g.jellies[0].off_screen();
}

test "the fish blinks while it is safe" {
    g = Game(rng=Random(10));
    g.safe = SAFE_TIME;
    shown: list[bool] = [];
    for _ in range(60) {
        g.safe -= 1.0 / 60.0;
        shown.append(g.blinking());
    }
    assert True in shown and False in shown;
    g.safe = 0.0;
    assert not g.blinking();
}

test "a long frame is cut short, so nothing jumps" {
    g = Game(rng=Random(11));
    g.jellies = [];
    g.advance(Pad(right=True), 5.0);
    assert abs(g.clock - 0.1) < 0.000001;
}

test "the game stops when it is over" {
    g = Game(rng=Random(12));
    g.phase = Phase.OVER;
    g.advance(Pad(right=True), 0.1);
    assert g.clock == 0.0;
}
