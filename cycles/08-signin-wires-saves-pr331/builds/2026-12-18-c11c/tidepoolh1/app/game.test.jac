test "food drops in at the top, then falls" {
    game = Game();
    for i = 0 while i < 50 with i += 1 {
        game.advance(Pad(), 0.02);
    }
    assert len(game.foods) == 1;
    assert game.foods[0].y > -FOOD_RADIUS;
}

test "a fish that touches food eats it, grows and scores" {
    game = Game();
    size_before = game.fish.size;
    game.foods.append(Food(x=game.fish.x, y=game.fish.y));
    game.advance(Pad(), 0.0001);
    assert game.score == POINTS_PER_FOOD;
    assert game.eaten == 1;
    assert game.fish.size == size_before + GROWTH_PER_FOOD;
    assert len(game.foods) == 0;
}

test "food out of the fish's reach is left alone" {
    game = Game();
    game.foods.append(Food(x=POOL_W - 10.0, y=POOL_H - 10.0));
    game.advance(Pad(), 0.0001);
    assert game.score == 0;
    assert len(game.foods) == 1;
}

test "food that sinks out of the pool is removed" {
    game = Game();
    game.foods.append(Food(x=10.0, y=POOL_H + FOOD_RADIUS + 1.0));
    game.advance(Pad(), 0.0001);
    assert len(game.foods) == 0;
}

test "a jellyfish that touches the fish costs a life and blinks it" {
    game = Game();
    game.jellies = [Jelly(x=game.fish.x, lane=game.fish.y, phase=0.0, speed=0.0, y=game.fish.y)];
    game.advance(Pad(), 0.0001);
    assert game.lives == LIVES - 1;
    assert game.hurt_timer > HURT_SECONDS - 0.01;
}

test "the fish cannot be hurt again for two seconds" {
    game = Game();
    game.jellies = [Jelly(x=game.fish.x, lane=game.fish.y, phase=0.0, speed=0.0, y=game.fish.y)];
    game.advance(Pad(), 0.0001);
    for i = 0 while i < 100 with i += 1 {
        game.advance(Pad(), 0.01);
    }
    assert game.lives == LIVES - 1;
    game.advance(Pad(), 1.1);
    game.jellies = [Jelly(x=game.fish.x, lane=game.fish.y, phase=0.0, speed=0.0, y=game.fish.y)];
    game.advance(Pad(), 0.0001);
    assert game.lives == LIVES - 2;
}

test "three hits end the game" {
    game = Game();
    for hit in range(LIVES) {
        game.hurt_timer = 0.0;
        game.jellies = [
            Jelly(x=game.fish.x, lane=game.fish.y, phase=0.0, speed=0.0, y=game.fish.y),
        ];
        game.advance(Pad(), 0.0001);
    }
    assert game.lives == 0;
    assert game.status == "over";
    game.advance(Pad(right=True), 1.0);
    assert game.fish.x == 480.0;
}

test "the fish blinks while it cannot be hurt" {
    game = Game();
    game.hurt_timer = HURT_SECONDS;
    seen_hidden = False;
    for i = 0 while i < 40 with i += 1 {
        game.hurt_timer = HURT_SECONDS - i * 0.05;
        if not game.fish_visible() {
            seen_hidden = True;
        }
    }
    assert seen_hidden;
    game.hurt_timer = 0.0;
    assert game.fish_visible();
}

test "growing enough brings the next tide, which has more jellyfish" {
    game = Game();
    game.fish.size = goal_size(1);
    game.advance(Pad(), 0.0001);
    assert game.level == 2;
    assert len(game.jellies) == jelly_count(2);
    assert game.tide_timer > 0.0;
}

test "the fifth tide is won" {
    game = Game(level=TIDE_COUNT);
    game.fish.size = goal_size(TIDE_COUNT);
    game.advance(Pad(), 0.0001);
    assert game.status == "won";
}
