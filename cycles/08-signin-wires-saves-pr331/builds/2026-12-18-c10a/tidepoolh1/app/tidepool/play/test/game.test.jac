test "food falls and the fish eats it when they touch" {
    g = Game(spawn_timer=5.0, phase="playing");
    g.food = [Food(x=g.fish.x, y=g.fish.y, speed=0.0)];
    g.advance(Pad(), 0.0);
    assert g.score == POINTS_PER_FOOD;
    assert len(g.food) == 0;
}

test "eating makes the fish bigger" {
    g = Game(spawn_timer=5.0, phase="playing");
    before = g.fish.size;
    g.food = [Food(x=g.fish.x, y=g.fish.y, speed=0.0)];
    g.advance(Pad(), 0.0);
    assert g.fish.size > before;
}

test "food far away is not eaten and falls" {
    g = Game(spawn_timer=5.0, phase="playing");
    g.food = [Food(x=10.0, y=10.0, speed=60.0)];
    g.advance(Pad(), 0.1);
    assert g.score == 0 and len(g.food) == 1 and g.food[0].y > 10.0;
}

test "food is spawned at the top of the pool" {
    g = Game(spawn_timer=0.0, phase="playing");
    g.advance(Pad(), 0.01);
    assert len(g.food) == 1 and g.food[0].y < 0.0;
    assert 0.0 <= g.food[0].x <= WIDTH;
}

test "touching a jellyfish costs one life and the fish cannot be hurt for two seconds" {
    g = Game(spawn_timer=5.0, phase="playing");
    g.jellies = [Jelly(x=g.fish.x, y=g.fish.y, base_y=g.fish.y, speed=0.0)];
    g.advance(Pad(), 0.0);
    assert g.lives == LIVES_AT_START - 1;
    assert g.invulnerable == HURT_PAUSE;
    g.advance(Pad(), 0.0);
    assert g.lives == LIVES_AT_START - 1;
}

test "the fish blinks while it cannot be hurt" {
    g = Game(spawn_timer=5.0, phase="playing");
    g.invulnerable = 1.0;
    seen_hidden = False;
    for i in range(20) {
        g.invulnerable = 1.0 - i * 0.05;
        if not g.fish_visible() {
            seen_hidden = True;
        }
    }
    assert seen_hidden;
}

test "losing the last life ends the game" {
    g = Game(spawn_timer=5.0, phase="playing");
    g.lives = 1;
    g.jellies = [Jelly(x=g.fish.x, y=g.fish.y, base_y=g.fish.y, speed=0.0)];
    g.advance(Pad(), 0.0);
    assert g.lives == 0 and g.phase == "over";
}

test "growing enough brings the next tide" {
    g = Game(spawn_timer=5.0, phase="playing");
    g.jellies = [];
    g.fish.size = tide_for(1).goal;
    g.advance(Pad(), 0.0);
    assert g.level == 2;
    assert g.fish.size == START_SIZE;
    assert g.banner > 0.0 and len(g.jellies) == tide_for(2).jelly_count;
}

test "the fifth tide is won" {
    g = Game(spawn_timer=5.0, phase="playing");
    g.jellies = [];
    g.level = LAST_LEVEL;
    g.fish.size = tide_for(LAST_LEVEL).goal;
    g.advance(Pad(), 0.0);
    assert g.phase == "won";
}

test "Enter starts a run from the title" {
    g = Game(spawn_timer=5.0);
    assert g.phase == "title";
    g.advance(Pad(start=True), 0.0);
    assert g.phase == "playing";
}

test "P pauses the run, which does not move, and P carries it on" {
    g = Game(spawn_timer=5.0, phase="playing");
    g.jellies = [];
    before = g.fish.x;
    g.advance(Pad(pause=True), 0.0);
    assert g.phase == "paused";
    g.advance(Pad(right=True), 0.5);
    assert g.fish.x == before;
    g.advance(Pad(pause=True), 0.0);
    assert g.phase == "playing";
}

test "a score that makes the board waits for a three letter name" {
    g = Game(spawn_timer=5.0, phase="playing", today="2026-12-18");
    g.jellies = [];
    g.score = 50;
    g.lives = 1;
    g.jellies = [Jelly(x=g.fish.x, y=g.fish.y, base_y=g.fish.y, speed=0.0)];
    g.advance(Pad(), 0.0);
    assert g.phase == "entering";
    g.advance(Pad(typed="abcd"), 0.0);
    assert g.name == "ABC";
    g.advance(Pad(start=True), 0.0);
    assert g.phase == "over";
    assert len(g.board.entries) == 1;
    assert g.board.entries[0].name == "ABC" and g.board.entries[0].points == 50;
    assert g.board.entries[0].day == "2026-12-18";
}

test "backspace removes the last letter of the name" {
    g = Game(phase="entering");
    g.ended_as = "over";
    g.advance(Pad(typed="xy"), 0.0);
    g.advance(Pad(backspace=True), 0.0);
    assert g.name == "X";
}

test "a score that misses the board ends the run at once" {
    g = Game(spawn_timer=5.0, phase="playing");
    g.jellies = [];
    for i in range(BOARD_SIZE) {
        g.board.add("TOP", 500, "2026-12-01");
    }
    g.score = 10;
    g.lives = 1;
    g.jellies = [Jelly(x=g.fish.x, y=g.fish.y, base_y=g.fish.y, speed=0.0)];
    g.advance(Pad(), 0.0);
    assert g.phase == "over";
}

test "Enter on the game over screen goes back to the title" {
    g = Game(phase="over");
    g.advance(Pad(start=True), 0.0);
    assert g.phase == "title";
}

test "a new tide clears the food and brings new jellyfish" {
    g = Game(spawn_timer=5.0, phase="playing");
    g.food = [Food(x=10.0, y=10.0, speed=0.0)];
    g.fish.size = tide_for(1).goal;
    g.advance(Pad(), 0.0);
    assert g.level == 2 and len(g.food) == 0;
    assert len(g.jellies) == tide_for(2).jelly_count;
}
