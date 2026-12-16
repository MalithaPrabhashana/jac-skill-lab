import os;

glob FRAME: float = 1.0 / 60.0;

def playing -> Game {
    game = Game(today="2026-12-17");
    game.advance(Pad(start=True), FRAME);
    return game;
}

def run_for(game: Game, pad: Pad, seconds: float) {
    for _ in range(int(seconds * 60.0)) {
        game.advance(pad, FRAME);
    }
}

def jelly_on(game: Game) -> Jelly {
    fish = game.fish;
    return Jelly(x=fish.x, base_y=fish.y, vx=0.0, phase=0.0, swing=0.0, y=fish.y);
}

def sting_out(game: Game) {
    for _ in range(game.lives) {
        game.guard = 0.0;
        game.jellies = [jelly_on(game)];
        game.sting();
    }
}

test "the game opens on the title, and Enter starts it" {
    game = Game();
    assert game.phase == Phase.TITLE;
    run_for(game, Pad(right=True), 1.0);
    assert game.phase == Phase.TITLE;
    assert game.fish.x == 480.0;
    game.advance(Pad(start=True), FRAME);
    assert game.phase == Phase.PLAYING;
    assert (game.score, game.lives, game.level) == (0, 3, 1);
    assert len(game.jellies) == tune_for(1).jellies;
}

test "the arrow keys move the fish through the game" {
    game = playing();
    run_for(game, Pad(left=True, up=True), 0.5);
    assert game.fish.x < 480.0 and game.fish.y < 320.0;
}

test "food drops in over time at random places and is gone at the sand" {
    game = playing();
    game.jellies = [];
    run_for(game, Pad(), 3.0);
    assert len(game.foods) >= 3;
    places = {int(food.x) for food in game.foods};
    assert len(places) == len(game.foods);
    for food in game.foods {
        assert 30.0 <= food.x <= POOL_W - 30.0;
    }
    run_for(game, Pad(), 15.0);
    for food in game.foods {
        assert food.y < FLOOR;
    }
}

test "eating food grows the fish and adds to the score" {
    game = playing();
    size = game.fish.size;
    game.foods = [
        Food(x=game.fish.x + 5.0, y=game.fish.y, fall=0.0),
        Food(x=10.0, y=600.0, fall=0.0),
    ];
    game.eat();
    assert game.eaten == 1;
    assert game.score == FOOD_POINTS;
    assert game.fish.size == size + GROW_BY;
    assert len(game.foods) == 1;
}

test "food is worth more on later levels" {
    game = playing();
    game.level = 3;
    game.foods = [Food(x=game.fish.x, y=game.fish.y, fall=0.0)];
    game.eat();
    assert game.score == FOOD_POINTS * 3;
}

test "a jellyfish's touch costs a life, then the fish is guarded for two seconds" {
    game = playing();
    game.jellies = [jelly_on(game)];
    game.sting();
    assert game.lives == 2;
    assert game.guard == GUARD_TIME;
    game.sting();
    assert game.lives == 2;
    game.jellies = [];
    run_for(game, Pad(), 1.9);
    assert game.guard > 0.0;
    run_for(game, Pad(), 0.2);
    assert game.guard == 0.0;
    game.jellies = [jelly_on(game)];
    game.sting();
    assert game.lives == 1;
}

test "a jellyfish that is not touching does no harm" {
    game = playing();
    far = jelly_on(game);
    far.x += 200.0;
    far.y += 200.0;
    game.jellies = [far];
    game.sting();
    assert game.lives == 3;
}

test "losing the third life ends the game" {
    game = playing();
    sting_out(game);
    assert game.lives == 0;
    assert game.phase == Phase.OVER;
    assert not game.won;
    run_for(game, Pad(right=True), 1.0);
    assert game.phase == Phase.OVER;
}

test "growing to the level's size brings the tide in, harder" {
    game = playing();
    game.score = 50;
    game.fish.size = tune_for(1).grow_to;
    game.foods = [Food(x=10.0, y=10.0, fall=0.0)];
    game.rise();
    assert game.level == 2;
    assert game.score == 50 + LEVEL_POINTS;
    assert game.fish.size == START_SIZE;
    assert game.foods == [];
    assert len(game.jellies) == tune_for(2).jellies;
    assert game.tide > 0.0 and game.guard > 0.0;
    for jelly in game.jellies {
        assert abs(jelly.x - game.fish.x) >= 160.0;
    }
}

test "the fish must grow a little more on each level" {
    game = playing();
    game.fish.size = tune_for(1).grow_to - 0.1;
    game.rise();
    assert game.level == 1;
}

test "growing through level 5 wins" {
    game = playing();
    for s in [9000, 8000, 7000, 6000, 5000] {
        game.board.add(Entry(name="BIG", score=s, day="2026-01-01"));
    }
    for level in range(1, LAST_LEVEL + 1) {
        assert game.level == level;
        game.fish.size = tune_for(level).grow_to;
        game.rise();
    }
    assert game.won;
    assert game.phase == Phase.WON;
    assert game.level == LAST_LEVEL;
}

test "P pauses the game and P again resumes it" {
    game = playing();
    run_for(game, Pad(), 1.0);
    game.advance(Pad(pause=True), FRAME);
    assert game.phase == Phase.PAUSED;
    (x, clock, foods) = (game.fish.x, game.clock, len(game.foods));
    run_for(game, Pad(right=True), 2.0);
    assert (game.fish.x, game.clock, len(game.foods)) == (x, clock, foods);
    game.advance(Pad(pause=True), FRAME);
    assert game.phase == Phase.PLAYING;
    run_for(game, Pad(right=True), 0.5);
    assert game.fish.x > x;
}

test "a new high score asks for a three-letter name and keeps it" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "scores.txt");
    game = Game(today="2026-12-17", board_path=path);
    game.advance(Pad(start=True), FRAME);
    game.score = 120;
    sting_out(game);
    assert game.phase == Phase.NAMING;
    game.advance(Pad(letters="ti"), FRAME);
    game.advance(Pad(start=True), FRAME);
    assert game.phase == Phase.NAMING;
    game.advance(Pad(letters="dex9"), FRAME);
    assert game.name == "TID";
    game.advance(Pad(erase=True), FRAME);
    game.advance(Pad(letters="p"), FRAME);
    assert game.name == "TIP";
    game.advance(Pad(start=True), FRAME);
    assert game.phase == Phase.OVER;
    assert game.rank == 0;
    assert game.board.entries == [Entry(name="TIP", score=120, day="2026-12-17")];
    assert load_board(path) == game.board;
}

test "a winner who makes the table names it, then sees the win screen" {
    game = playing();
    for level in range(1, LAST_LEVEL + 1) {
        game.fish.size = tune_for(level).grow_to;
        game.rise();
    }
    assert game.phase == Phase.NAMING;
    game.advance(Pad(letters="WIN"), FRAME);
    game.advance(Pad(start=True), FRAME);
    assert game.phase == Phase.WON;
}

test "a score that does not make the table goes straight to game over" {
    game = playing();
    for s in [500, 400, 300, 200, 100] {
        game.board.add(Entry(name="OLD", score=s, day="2026-01-01"));
    }
    game.score = 50;
    sting_out(game);
    assert game.phase == Phase.OVER;
    assert game.rank == -1;
    assert len(game.board.entries) == 5;
}

test "a score of nothing is not a high score" {
    game = playing();
    sting_out(game);
    assert game.phase == Phase.OVER;
}

test "Enter on the end screen goes back to the title, and the next game starts afresh" {
    game = playing();
    game.score = 70;
    game.level = 3;
    game.board.add(Entry(name="TOP", score=900, day="2026-01-01"));
    for s in [800, 700, 600, 500] {
        game.board.add(Entry(name="OLD", score=s, day="2026-01-01"));
    }
    sting_out(game);
    game.advance(Pad(start=True), FRAME);
    assert game.phase == Phase.TITLE;
    game.advance(Pad(start=True), FRAME);
    assert game.phase == Phase.PLAYING;
    assert (game.score, game.lives, game.level, game.fish.size) == (0, 3, 1, START_SIZE);
    assert len(game.board.entries) == 5;
}

test "a whole game played by a seeded swimmer is the same every time" {
    def play -> tuple[int, int, int, str] {
        game = Game(today="2026-12-17");
        game.advance(Pad(start=True), FRAME);
        for i in range(60 * 90) {
            turn = (i // 90) % 4;
            pad = Pad(left=turn == 0, up=turn == 1, right=turn == 2, down=turn == 3);
            game.advance(pad, FRAME);
            if game.phase != Phase.PLAYING {
                break;
            }
        }
        return (game.score, game.eaten, game.level, game.phase.name);
    }
    first = play();
    assert first == play();
    assert first[1] > 0;
    assert first[0] >= first[1] * FOOD_POINTS;
}
