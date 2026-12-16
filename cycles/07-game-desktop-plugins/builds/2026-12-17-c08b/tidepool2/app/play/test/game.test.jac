def playing(seed: int) -> Game {
    g = Game(rng=Random(seed));
    g.reset();
    g.jellies = [];
    return g;
}

def run_for(g: Game, seconds: float) {
    steps = int(seconds / 0.05);
    for _ in range(steps) {
        g.advance(Pad(), 0.05);
    }
}

test "the game opens on the title and Enter starts it" {
    g = Game(rng=Random(1));
    assert g.phase == Phase.TITLE;
    g.advance(Pad(right=True), 0.5);
    assert g.phase == Phase.TITLE;
    assert g.fish.x == POOL_W / 2.0;
    g.advance(Pad(start=True), 0.01);
    assert g.phase == Phase.PLAYING;
    assert g.lives == START_LIVES and g.score == 0 and g.level_no == 1;
}

test "the keys move the fish while playing" {
    g = playing(1);
    x = g.fish.x;
    g.advance(Pad(right=True), 0.2);
    assert g.fish.x > x;
}

test "food falls at random places from the surface" {
    g = playing(4);
    run_for(g, 5.0);
    assert len(g.foods) >= 3;
    xs = {int(f.x) for f in g.foods};
    assert len(xs) == len(g.foods);
    assert all([f.y > SURFACE - FOOD_RADIUS - 1.0 for f in g.foods]);
}

test "the same seed drops the same food" {
    a = playing(9);
    b = playing(9);
    run_for(a, 3.0);
    run_for(b, 3.0);
    assert [f.x for f in a.foods] == [f.x for f in b.foods];
}

test "eating food grows the fish and scores by the level" {
    g = playing(1);
    g.foods = [Food(x=g.fish.x, y=g.fish.y, speed=0.0)];
    r = g.fish.radius;
    g.advance(Pad(), 0.01);
    assert g.score == FOOD_POINTS;
    assert g.fish.radius == r + GROWTH;
    assert g.eaten == 1;
    assert len([f for f in g.foods if f.speed == 0.0]) == 0;
    g.level_no = 3;
    g.foods = [Food(x=g.fish.x, y=g.fish.y, speed=0.0)];
    g.advance(Pad(), 0.01);
    assert g.score == FOOD_POINTS + FOOD_POINTS * 3;
}

test "food that reaches the bottom is gone uneaten" {
    g = playing(1);
    g.fish.x = 40.0;
    g.foods = [Food(x=800.0, y=POOL_H - 2.0, speed=200.0)];
    g.food_wait = 99.0;
    g.advance(Pad(), 0.1);
    assert g.foods == [];
    assert g.score == 0;
}

test "a jellyfish costs a life, then the fish cannot be hurt for two seconds" {
    g = playing(2);
    g.food_wait = 99.0;
    g.jellies = [Jelly(x=g.fish.x, base_y=g.fish.y, heading=1.0, speed=0.0, amp=0.0)];
    g.advance(Pad(), 0.01);
    assert g.lives == START_LIVES - 1;
    assert g.fish.is_guarded();
    run_for(g, 1.9);
    assert g.lives == START_LIVES - 1;
    run_for(g, 0.2);
    assert g.lives == START_LIVES - 2;
}

test "losing the last life ends the game" {
    g = playing(2);
    g.food_wait = 99.0;
    g.jellies = [Jelly(x=g.fish.x, base_y=g.fish.y, heading=1.0, speed=0.0, amp=0.0)];
    run_for(g, 10.0);
    assert g.lives == 0;
    assert g.phase == Phase.OVER;
}

test "jellyfish that swim past come back from a side" {
    g = playing(5);
    g.jellies = [Jelly(x=POOL_W + OFFSTAGE - 1.0, base_y=300.0, heading=1.0, speed=100.0)];
    g.advance(Pad(), 0.05);
    assert len(g.jellies) == 1;
    j = g.jellies[0];
    assert j.x < 0.0 or j.x > POOL_W;
    assert not j.is_past();
}

test "each level brings as many jellyfish as it says" {
    g = Game(rng=Random(3));
    g.reset();
    assert len(g.jellies) == LEVELS[0].jellies;
    g.level_no = 4;
    g.start_level();
    assert len(g.jellies) == LEVELS[3].jellies;
}

test "growing to the goal brings the tide, a bonus and the next level" {
    g = playing(3);
    g.fish.radius = g.level().goal_radius;
    g.advance(Pad(), 0.01);
    assert g.phase == Phase.TIDE;
    assert g.score == LEVEL_BONUS;
    assert g.foods == [] and g.jellies == [];
    run_for(g, TIDE_TIME + 0.2);
    assert g.phase == Phase.PLAYING;
    assert g.level_no == 2;
    assert len(g.jellies) == LEVELS[1].jellies;
    assert g.fish.radius == START_RADIUS;
}

test "the water turns to the next level's colour as the tide comes in" {
    g = playing(3);
    first = LEVELS[0].water;
    assert g.water() == first;
    g.fish.radius = g.level().goal_radius;
    g.advance(Pad(), 0.01);
    run_for(g, TIDE_TIME / 2.0);
    mid = g.water();
    assert mid != first and mid != LEVELS[1].water;
    run_for(g, TIDE_TIME);
    assert g.water() == LEVELS[1].water;
}

test "finishing level five wins the game" {
    g = playing(3);
    for n in range(1, 6) {
        assert g.level_no == n;
        g.jellies = [];
        g.fish.radius = g.level().goal_radius;
        g.advance(Pad(), 0.01);
        run_for(g, TIDE_TIME + 0.2);
    }
    assert g.phase == Phase.WON;
    assert g.score == LEVEL_BONUS * 15;
}

test "P pauses and resumes, and nothing moves while paused" {
    g = playing(1);
    run_for(g, 1.0);
    g.advance(Pad(pause=True), 0.01);
    assert g.phase == Phase.PAUSED;
    x = g.fish.x;
    ys = [f.y for f in g.foods];
    g.advance(Pad(right=True), 0.5);
    assert g.fish.x == x;
    assert [f.y for f in g.foods] == ys;
    g.advance(Pad(pause=True), 0.01);
    assert g.phase == Phase.PLAYING;
    g.advance(Pad(right=True), 0.2);
    assert g.fish.x > x;
}

test "a high score asks for three letters and keeps them" {
    g = playing(1);
    g.score = 250;
    g.finish(Phase.OVER);
    assert g.naming;
    g.advance(Pad(typed="s"), 0.01);
    g.advance(Pad(typed="x"), 0.01);
    g.advance(Pad(erase=True), 0.01);
    assert g.name == "S";
    g.advance(Pad(start=True), 0.01);
    assert g.naming;
    g.advance(Pad(typed="e7a"), 0.01);
    g.advance(Pad(typed="q"), 0.01);
    assert g.name == "SEA";
    g.advance(Pad(start=True), 0.01);
    assert not g.naming;
    assert g.rank == 0;
    assert g.scores.entries[0].name == "SEA" and g.scores.entries[0].score == 250;
    assert g.phase == Phase.OVER;
    g.advance(Pad(start=True), 0.01);
    assert g.phase == Phase.TITLE;
}

test "a score that does not make the five asks for no name" {
    g = playing(1);
    for p in [500, 400, 300, 200, 100] {
        g.scores.add(ScoreEntry(name="TOP", score=p, day="2026-01-01"));
    }
    g.score = 50;
    g.finish(Phase.WON);
    assert not g.naming;
    g.advance(Pad(start=True), 0.01);
    assert g.phase == Phase.TITLE;
}

test "a new game after the end starts afresh and keeps the high scores" {
    g = playing(1);
    g.score = 80;
    g.lives = 0;
    g.level_no = 3;
    g.finish(Phase.OVER);
    g.advance(Pad(typed="abc"), 0.01);
    g.advance(Pad(start=True), 0.01);
    g.advance(Pad(start=True), 0.01);
    g.advance(Pad(start=True), 0.01);
    assert g.phase == Phase.PLAYING;
    assert g.score == 0 and g.lives == START_LIVES and g.level_no == 1;
    assert len(g.scores.entries) == 1;
}

test "a long frame is cut down so nothing jumps through a jellyfish" {
    g = playing(1);
    g.food_wait = 99.0;
    x = g.fish.x;
    g.advance(Pad(right=True), 5.0);
    assert g.fish.x - x <= MAX_SPEED * 0.1 + 0.001;
}
