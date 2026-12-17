test "enter starts a game from the title" {
    session = Session();
    session.update(Pad(), Press(), 0.0, "2026-12-18");
    assert session.screen == "title";
    session.update(Pad(), Press(enter=True), 0.0, "2026-12-18");
    assert session.screen == "play";
}

test "p pauses the game, and p again resumes it" {
    session = Session(screen="play");
    session.update(Pad(), Press(pause=True), 0.1, "2026-12-18");
    assert session.screen == "paused";
    before = session.game.fish.x;
    session.update(Pad(right=True), Press(), 0.5, "2026-12-18");
    assert session.game.fish.x == before;
    session.update(Pad(), Press(pause=True), 0.0, "2026-12-18");
    assert session.screen == "play";
}

test "a game that ends with no high score goes to the end screen" {
    session = Session(screen="play");
    session.game.lives = 1;
    session.game.jellies = [
        Jelly(
            x=session.game.fish.x,
            lane=session.game.fish.y,
            phase=0.0,
            speed=0.0,
            y=session.game.fish.y,
        ),
    ];
    session.update(Pad(), Press(), 0.0001, "2026-12-18");
    assert session.game.status == "over";
    assert session.screen == "end";
    assert session.ending == "over";
    assert not session.changed;
}

test "a high score asks for three letters, then saves them with the date" {
    session = Session(screen="play");
    session.game.score = 120;
    session.game.lives = 1;
    session.game.jellies = [
        Jelly(
            x=session.game.fish.x,
            lane=session.game.fish.y,
            phase=0.0,
            speed=0.0,
            y=session.game.fish.y,
        ),
    ];
    session.update(Pad(), Press(), 0.0001, "2026-12-18");
    assert session.screen == "name";
    session.update(Pad(), Press(letters="an"), 0.0, "2026-12-18");
    session.update(Pad(), Press(enter=True), 0.0, "2026-12-18");
    assert session.screen == "name";
    session.update(Pad(), Press(letters="x9z"), 0.0, "2026-12-18");
    assert session.initials == "ANX";
    session.update(Pad(), Press(letters="q"), 0.0, "2026-12-18");
    assert session.initials == "ANX";
    session.update(Pad(), Press(enter=True), 0.0, "2026-12-18");
    assert session.screen == "end";
    assert session.changed;
    assert len(session.table) == 1;
    assert session.table[0].name == "ANX" and session.table[0].points == 120;
    assert session.table[0].when == "2026-12-18";
}

test "backspace takes a letter back off the initials" {
    session = Session(screen="name", initials="AB");
    session.update(Pad(), Press(backspace=True), 0.0, "2026-12-18");
    assert session.initials == "A";
}

test "enter on the end screen returns to the title" {
    session = Session(screen="end");
    session.update(Pad(), Press(enter=True), 0.0, "2026-12-18");
    assert session.screen == "title";
}
