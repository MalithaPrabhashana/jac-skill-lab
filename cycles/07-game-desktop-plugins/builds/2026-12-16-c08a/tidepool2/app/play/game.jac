"""The game's state and its rules, stepped by advance(pad, dt) in fixed small steps."""

import from random { Random }

glob STEP: float = 1.0 / 120.0,
     FOOD_POINTS: int = 10,
     LEVEL_BONUS: int = 100,
     START_LIVES: int = 3,
     GUARD_TIME: float = 2.0,
     TIDE_TIME: float = 2.5,
     JELLY_GAP: float = 1.6,
     END_PAUSE: float = 0.8,
     NAME_LENGTH: int = 3;

enum Mode {
    TITLE,
    PLAYING,
    PAUSED,
    TIDE,
    NAMING,
    OVER,
    WON,
}

obj Pad {
    has up: bool = False,
        down: bool = False,
        left: bool = False,
        right: bool = False,
        start: bool = False,
        pause: bool = False,
        erase: bool = False,
        letters: str = "";
}

obj Game {
    has seed: int = 0,
        rng: Random = Random(0),
        scores: Scores = Scores(),
        today: str = "",
        mode: Mode = Mode.TITLE,
        paused_from: Mode = Mode.PLAYING,
        won: bool = False,
        name: str = "",
        new_rank: int = -1,
        scores_dirty: bool = False,
        end_time: float = 0.0,
        fish: Fish = Fish(x=0.0, y=0.0),
        foods: list[Food] = [],
        jellies: list[Jelly] = [],
        level: int = 1,
        score: int = 0,
        lives: int = 3,
        eaten: int = 0,
        food_timer: float = 0.0,
        jelly_timer: float = 0.0,
        tide_left: float = 0.0,
        clock: float = 0.0,
        lag: float = 0.0;

    def postinit;
    def new_game;
    def start_level(n: int);
    def advance(pad: Pad, dt: float);
    def press(pad: Pad);
    def type_name(pad: Pad);
    def finish(won: bool);
    def step(pad: Pad, dt: float);
    def swim(pad: Pad, dt: float);
    def drop_food;
    def feed(dt: float);
    def send_jelly;
    def sting(dt: float);
    def check_growth;
    def tide(dt: float);
}
