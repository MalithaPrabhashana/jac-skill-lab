def run_for(game: Game, pad: Pad, seconds: float) {
    for _ in range(int(seconds * 60.0)) {
        game.advance(pad, 1.0 / 60.0);
    }
}

def playing(seed: int = 1) -> Game {
    game = Game(seed=seed, today="2026-12-16");
    game.advance(Pad(start=True), 0.0);
    return game;
}

def quiet(game: Game) -> Game {
    game.foods = [];
    game.jellies = [];
    game.food_timer = 1000.0;
    game.jelly_timer = 1000.0;
    return game;
}

def food_at_fish(game: Game) {
    game.foods.append(Food(x=game.fish.x, y=game.fish.y, speed=0.0));
}

def jelly_at_fish(game: Game) {
    game.jellies.append(
        Jelly(x=game.fish.x, line=game.fish.y - 6.0, heading=1.0, speed=0.0, swing=0.0)
    );
}

test "the game opens on the title and waits for Enter" {
    game = Game(seed=1);
    assert game.mode == Mode.TITLE;
    run_for(game, Pad(right=True, pause=True, letters="x"), 1.0);
    assert game.mode == Mode.TITLE;
    assert game.score == 0 and len(game.foods) == 0;
    game.advance(Pad(start=True), 1.0 / 60.0);
    assert game.mode == Mode.PLAYING;
    assert game.level == 1 and game.lives == START_LIVES and game.score == 0;
}

test "the arrow keys move the fish" {
    game = quiet(playing());
    (x, y) = (game.fish.x, game.fish.y);
    run_for(game, Pad(right=True, up=True), 0.5);
    assert game.fish.x > x + 50.0 and game.fish.y < y - 50.0;
    (x, y) = (game.fish.x, game.fish.y);
    run_for(game, Pad(left=True, down=True), 0.5);
    assert game.fish.x < x and game.fish.y > y;
}

test "food falls at random places in the pool" {
    game = playing();
    game.jelly_timer = 1000.0;
    seen = set[int]();
    run_for(game, Pad(), 6.0);
    for food in game.foods {
        assert 0.0 < food.x < WIDTH;
        seen.add(int(food.x) // 100);
    }
    assert len(game.foods) >= 4, f"{len(game.foods)} pieces";
    assert len(seen) >= 3, "spread over the pool";
}

test "food that reaches the sand is gone" {
    game = quiet(playing());
    game.fish.x = 50.0;
    game.foods.append(Food(x=600.0, y=FLOOR - 20.0, speed=100.0));
    run_for(game, Pad(), 1.0);
    assert len(game.foods) == 0;
    assert game.score == 0;
}

test "eating food grows the fish and adds to the score" {
    game = quiet(playing());
    size = game.fish.radius;
    food_at_fish(game);
    run_for(game, Pad(), 0.1);
    assert len(game.foods) == 0;
    assert game.score == FOOD_POINTS;
    assert game.eaten == 1;
    assert game.fish.radius == size + GROW;
}

test "food is worth more on later levels" {
    game = quiet(playing());
    game.start_level(3);
    quiet(game);
    food_at_fish(game);
    run_for(game, Pad(), 0.1);
    assert game.score == FOOD_POINTS * 3;
}

test "a jellyfish sting costs a life and guards the fish for 2 seconds" {
    game = quiet(playing());
    jelly_at_fish(game);
    run_for(game, Pad(), 0.1);
    assert game.lives == START_LIVES - 1;
    assert not game.fish.can_be_hurt();
    run_for(game, Pad(), 1.8);
    assert game.lives == START_LIVES - 1, "no second sting while guarded";
    run_for(game, Pad(), 0.3);
    assert game.lives == START_LIVES - 2, "stung again once the guard is gone";
}

test "jellyfish come in, up to the level's number" {
    game = playing();
    game.food_timer = 1000.0;
    game.fish.x = 30.0;
    game.fish.y = SURFACE + 20.0;
    most = 0;
    for _ in range(int(20.0 * 60.0)) {
        game.advance(Pad(), 1.0 / 60.0);
        most = max(most, len(game.jellies));
        game.fish.guard = 10.0;
    }
    assert most == level_spec(1).jellies;
    game.start_level(4);
    game.food_timer = 1000.0;
    most = 0;
    for _ in range(int(20.0 * 60.0)) {
        game.advance(Pad(), 1.0 / 60.0);
        most = max(most, len(game.jellies));
        game.fish.guard = 10.0;
    }
    assert most == level_spec(4).jellies;
}

test "losing the last life ends the game" {
    game = quiet(playing());
    for _ in range(START_LIVES) {
        jelly_at_fish(game);
        run_for(game, Pad(), 0.1);
        game.jellies = [];
        game.fish.guard = 0.0;
    }
    assert game.lives == 0;
    assert game.mode == Mode.OVER, "no score, so no name to enter";
    assert not game.won;
}

test "growing big enough brings the tide and the next level" {
    game = quiet(playing());
    while game.fish.radius + GROW < GOAL_RADIUS {
        food_at_fish(game);
        run_for(game, Pad(), 0.05);
    }
    assert game.mode == Mode.PLAYING and game.level == 1;
    score = game.score;
    food_at_fish(game);
    run_for(game, Pad(), 0.05);
    assert game.mode == Mode.TIDE;
    assert game.score == score + FOOD_POINTS + LEVEL_BONUS;
    run_for(game, Pad(), TIDE_TIME + 0.1);
    assert game.mode == Mode.PLAYING;
    assert game.level == 2;
    assert game.fish.radius == START_RADIUS;
    assert game.lives == START_LIVES;
}

test "the tide comes in after about twelve pieces of food" {
    eaten = int((GOAL_RADIUS - START_RADIUS) / GROW + 0.999);
    assert 10 <= eaten <= 14, f"{eaten}";
}

test "clearing the last level wins" {
    game = quiet(playing());
    game.start_level(LAST_LEVEL);
    quiet(game);
    game.fish.radius = GOAL_RADIUS - 0.5;
    food_at_fish(game);
    run_for(game, Pad(), 0.05);
    assert game.won;
    assert game.mode == Mode.NAMING, "a winning score makes the table";
}

test "a full game can be won by eating, level after level" {
    game = quiet(playing());
    for n in range(1, LAST_LEVEL + 1) {
        assert game.level == n;
        while game.mode == Mode.PLAYING {
            food_at_fish(game);
            run_for(game, Pad(), 0.05);
        }
        if n < LAST_LEVEL {
            assert game.mode == Mode.TIDE;
            run_for(game, Pad(), TIDE_TIME + 0.1);
            quiet(game);
        }
    }
    assert game.won and game.mode == Mode.NAMING;
    assert game.score > 0;
}

test "P pauses and resumes, and nothing moves while paused" {
    game = quiet(playing());
    run_for(game, Pad(right=True), 0.2);
    game.advance(Pad(pause=True), 1.0 / 60.0);
    assert game.mode == Mode.PAUSED;
    (x, clock) = (game.fish.x, game.clock);
    run_for(game, Pad(right=True), 1.0);
    assert game.fish.x == x and game.clock == clock;
    game.advance(Pad(pause=True), 1.0 / 60.0);
    assert game.mode == Mode.PLAYING;
    run_for(game, Pad(right=True), 0.2);
    assert game.fish.x > x;
}

test "the tide can be paused too" {
    game = quiet(playing());
    game.fish.radius = GOAL_RADIUS - 0.5;
    food_at_fish(game);
    run_for(game, Pad(), 0.05);
    assert game.mode == Mode.TIDE;
    game.advance(Pad(pause=True), 1.0 / 60.0);
    run_for(game, Pad(), TIDE_TIME + 1.0);
    assert game.mode == Mode.PAUSED and game.level == 1;
    game.advance(Pad(pause=True), 1.0 / 60.0);
    assert game.mode == Mode.TIDE;
}

test "a new high score asks for a three-letter name" {
    game = quiet(playing());
    food_at_fish(game);
    run_for(game, Pad(), 0.05);
    for _ in range(START_LIVES) {
        game.fish.guard = 0.0;
        jelly_at_fish(game);
        run_for(game, Pad(), 0.05);
        game.jellies = [];
    }
    assert game.mode == Mode.NAMING;
    game.advance(Pad(letters="s1"), 1.0 / 60.0);
    game.advance(Pad(letters="e"), 1.0 / 60.0);
    assert game.name == "SE", "letters only, in capitals";
    game.advance(Pad(start=True), 1.0 / 60.0);
    assert game.mode == Mode.NAMING, "Enter waits for three letters";
    game.advance(Pad(erase=True, letters="x"), 1.0 / 60.0);
    assert game.name == "SX";
    game.advance(Pad(letters="ayz"), 1.0 / 60.0);
    assert game.name == "SXA", "no more than three";
    assert not game.scores_dirty;
    game.advance(Pad(start=True), 1.0 / 60.0);
    assert game.mode == Mode.OVER;
    assert game.scores_dirty;
    assert game.new_rank == 0;
    best = game.scores.entries[0];
    assert best.name == "SXA" and best.score == FOOD_POINTS and best.day == "2026-12-16";
}

test "a score that does not make the table skips the name" {
    table = Scores();
    for i in range(TABLE_SIZE) {
        table.add(Entry(name="TOP", score=1000 + i, day="2026-12-01"));
    }
    game = Game(seed=1, scores=table);
    game.advance(Pad(start=True), 0.0);
    quiet(game);
    food_at_fish(game);
    run_for(game, Pad(), 0.05);
    game.score = 500;
    game.finish(False);
    assert game.mode == Mode.OVER;
    assert game.new_rank == -1 and not game.scores_dirty;
}

test "Enter on the end screen starts a new game, after a moment" {
    game = quiet(playing());
    game.score = 0;
    game.finish(False);
    assert game.mode == Mode.OVER;
    game.advance(Pad(start=True), 1.0 / 60.0);
    assert game.mode == Mode.OVER, "a key held from play does not skip the screen";
    run_for(game, Pad(), END_PAUSE);
    game.advance(Pad(start=True), 1.0 / 60.0);
    assert game.mode == Mode.PLAYING;
    assert game.level == 1 and game.score == 0 and game.lives == START_LIVES;
    assert not game.won and game.new_rank == -1;
}

test "the same seed plays the same game" {
    first = playing(seed=7);
    second = playing(seed=7);
    pad = Pad(right=True, down=True);
    run_for(first, pad, 5.0);
    run_for(second, pad, 5.0);
    assert [f.x for f in first.foods] == [f.x for f in second.foods];
    assert [j.y for j in first.jellies] == [j.y for j in second.jellies];
    assert first.score == second.score and first.lives == second.lives;
}

test "the game plays the same at 30 and 60 frames a second" {
    slow = quiet(playing());
    fast = quiet(playing());
    for _ in range(30) {
        slow.advance(Pad(right=True), 1.0 / 30.0);
    }
    for _ in range(60) {
        fast.advance(Pad(right=True), 1.0 / 60.0);
    }
    assert abs(slow.fish.x - fast.fish.x) < 3.0, f"{slow.fish.x} and {fast.fish.x}";
}

test "a long stall does not throw the fish across the pool" {
    game = quiet(playing());
    x = game.fish.x;
    game.advance(Pad(right=True), 5.0);
    assert game.fish.x - x < MAX_SPEED * 0.25 + 1.0;
}
