test "the game waits on the title until Enter starts a run" {
    g = Game();
    g.advance(Pad(), 0.1);
    assert g.phase == "title";
    g.advance(Pad(enter_now=True), 0.1);
    assert g.phase == "play";
    assert g.lives == 3;
    assert g.score == 0;
}

test "eating food grows the fish and adds to the score" {
    g = Game();
    g.begin_run();
    g.foods = [Food(x=g.fish.x, y=g.fish.y, fall=0.0)];
    g.advance(Pad(), 0.001);
    assert g.score == 10;
    assert g.fish.size > 1.19;
    assert len(g.foods) == 1;
}

test "food that falls past the bottom of the pool is gone" {
    g = Game();
    g.begin_run();
    g.foods = [Food(x=10.0, y=POOL_H + 100.0, fall=0.0)];
    g.advance(Pad(), 0.001);
    for food in g.foods {
        assert food.y < POOL_H;
    }
}

test "a jelly touch costs a life, then nothing for 2 seconds" {
    g = Game();
    g.begin_run();
    g.jellies = [Jelly(x=g.fish.x, base=g.fish.y, speed=0.0)];
    g.advance(Pad(), 0.01);
    assert g.lives == 2;
    assert g.hurt > 1.9;
    g.advance(Pad(), 0.01);
    assert g.lives == 2;
}

test "a jelly that is not touching costs nothing" {
    g = Game();
    g.begin_run();
    g.jellies = [Jelly(x=g.fish.x + 300.0, base=g.fish.y, speed=0.0)];
    g.advance(Pad(), 0.01);
    assert g.lives == 3;
    assert g.hurt == 0.0;
}

test "three touches end the run in game over" {
    g = Game();
    g.begin_run();
    for i in range(3) {
        g.hurt = 0.0;
        g.jellies = [Jelly(x=g.fish.x, base=g.fish.y, speed=0.0)];
        g.advance(Pad(), 0.01);
    }
    assert g.lives == 0;
    assert g.phase == "over";
    assert not g.dirty;
}

test "growing to the goal starts the next level with a fresh fish" {
    g = Game();
    g.begin_run();
    g.fish.size = 2.5;
    g.advance(Pad(), 0.01);
    assert g.level == 2;
    assert g.fish.size == 1.0;
    assert len(g.jellies) == level_of(2).jellies;
}

test "reaching the goal of the last level wins" {
    g = Game();
    g.begin_run();
    g.start_level(5);
    g.fish.size = 4.1;
    g.advance(Pad(), 0.01);
    assert g.phase == "won";
}

test "pausing holds the fish still until P is pressed again" {
    g = Game();
    g.begin_run();
    g.advance(Pad(pause_now=True), 0.01);
    assert g.paused;
    x = g.fish.x;
    g.advance(Pad(right=True), 0.5);
    assert g.fish.x == x;
    g.advance(Pad(pause_now=True), 0.01);
    assert not g.paused;
    g.advance(Pad(right=True), 0.5);
    assert g.fish.x > x;
}

test "a score that makes the table asks for three letters, then saves it" {
    g = Game();
    g.begin_run();
    g.today = "2026-12-18";
    g.score = 50;
    g.end_run("over");
    assert g.phase == "name";
    g.advance(Pad(letter=65), 0.0);
    g.advance(Pad(letter=110), 0.0);
    g.advance(Pad(enter_now=True), 0.0);
    assert g.phase == "name";
    g.advance(Pad(letter=97), 0.0);
    assert g.name == "ANA";
    g.advance(Pad(enter_now=True), 0.0);
    assert g.phase == "over";
    assert len(g.best) == 1;
    assert g.best[0].name == "ANA";
    assert g.best[0].score == 50;
    assert g.best[0].date == "2026-12-18";
    assert g.dirty;
}

test "the name takes letters only, and backspace removes one" {
    g = Game();
    g.begin_run();
    g.score = 5;
    g.end_run("won");
    g.advance(Pad(letter=49), 0.0);
    g.advance(Pad(letter=66), 0.0);
    g.advance(Pad(letter=67), 0.0);
    assert g.name == "BC";
    g.advance(Pad(backspace_now=True), 0.0);
    assert g.name == "B";
    g.advance(Pad(letter=68), 0.0);
    g.advance(Pad(letter=69), 0.0);
    assert g.name == "BDE";
    g.advance(Pad(enter_now=True), 0.0);
    assert g.phase == "won";
}

test "a score that does not make the table goes straight to the end screen" {
    g = Game();
    g.load_scores("A|100|d\nB|90|d\nC|80|d\nD|70|d\nE|60|d");
    g.begin_run();
    g.score = 50;
    g.end_run("over");
    assert g.phase == "over";
    assert not g.dirty;
    g.advance(Pad(enter_now=True), 0.0);
    assert g.phase == "title";
}

test "saved scores come back from their text" {
    g = Game();
    g.load_scores("ANA|120|2026-12-17");
    assert len(g.best) == 1;
    assert g.scores_text() == "ANA|120|2026-12-17";
}
