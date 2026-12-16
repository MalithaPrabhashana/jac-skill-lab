import os;

glob FRAME: float = 1.0 / 60.0;

def lose_game(a: Arcade) {
    a.game.lives = 1;
    a.game.jellies = [Jelly(x=a.game.fish.x, base_y=a.game.fish.y, vx=0.0, amplitude=0.0)];
    a.advance(Pad(), FRAME);
}

test "the title waits for Enter" {
    a = Arcade();
    a.advance(Pad(right=True), FRAME);
    assert a.screen == Screen.TITLE;
    a.advance(Pad(start=True), FRAME);
    assert a.screen == Screen.PLAYING;
}

test "P pauses and resumes, and nothing moves while paused" {
    a = Arcade();
    a.advance(Pad(start=True), FRAME);
    a.advance(Pad(pause=True), FRAME);
    assert a.screen == Screen.PAUSED;
    x = a.game.fish.x;
    clock = a.game.clock;
    for _ in range(30) {
        a.advance(Pad(right=True), FRAME);
    }
    assert a.game.fish.x == x and a.game.clock == clock;
    a.advance(Pad(pause=True), FRAME);
    assert a.screen == Screen.PLAYING;
    a.advance(Pad(right=True), FRAME);
    assert a.game.fish.x > x;
}

test "a first score asks for a name and saves it with the date" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "scores.txt");
    a = Arcade(save_path=path, today="2026-12-16");
    a.advance(Pad(start=True), FRAME);
    a.game.score = 120;
    lose_game(a);
    assert a.screen == Screen.NAMING;
    a.advance(Pad(typed="a1b"), FRAME);
    assert a.name == "AB";
    a.advance(Pad(start=True), FRAME);
    assert a.screen == Screen.NAMING;
    a.advance(Pad(erase=True), FRAME);
    a.advance(Pad(typed="zqx"), FRAME);
    assert a.name == "AZQ";
    a.advance(Pad(start=True), FRAME);
    assert a.screen == Screen.OVER;
    assert a.rank == 0;
    kept = Scores.load(path);
    assert len(kept.entries) == 1;
    assert kept.entries[0] == Entry(name="AZQ", score=120, date="2026-12-16");
}

test "a score too low for the table goes straight to game over" {
    table = Scores();
    for n in range(5) {
        table.add("AAA", 1000 + n, "2026-01-01");
    }
    a = Arcade(scores=table);
    a.advance(Pad(start=True), FRAME);
    a.game.score = 50;
    lose_game(a);
    assert a.screen == Screen.OVER;
    a.advance(Pad(start=True), FRAME);
    assert a.screen == Screen.PLAYING and a.game.score == 0 and a.game.lives == 3;
}

test "winning shows the win screen after the name" {
    a = Arcade();
    a.advance(Pad(start=True), FRAME);
    a.game.start_level(5);
    a.game.fish.size = 37.5;
    a.game.jellies = [];
    a.game.foods = [Food(x=a.game.fish.x, y=a.game.fish.y, speed=0.0)];
    a.advance(Pad(), FRAME);
    assert a.screen == Screen.NAMING;
    a.advance(Pad(typed="WIN"), FRAME);
    a.advance(Pad(start=True), FRAME);
    assert a.screen == Screen.WON;
}
