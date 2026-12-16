"""The game's state and its rules, stepped by advance(pad, dt)."""

import from random { Random }

glob STEP: float = 1.0 / 120.0,
     FOOD_POINTS: int = 10,
     LEVEL_BONUS: int = 100,
     START_LIVES: int = 3,
     TIDE_TIME: float = 2.5;

enum Phase {
    TITLE,
    PLAYING,
    PAUSED,
    TIDE,
    OVER,
    WON,
}

obj Game {
    has fish: Fish = Fish(),
        foods: list[Food] = [],
        jellies: list[Jelly] = [],
        phase: Phase = Phase.TITLE,
        level_no: int = 1,
        lives: int = START_LIVES,
        score: int = 0,
        eaten: int = 0,
        clock: float = 0.0,
        food_wait: float = 0.5,
        tide_left: float = 0.0,
        scores: HighScores = HighScores(),
        naming: bool = False,
        name: str = "",
        rank: int = -1,
        rng: Random = Random();

    def postinit;
    def level -> Level;
    def water -> Tint;
    def start_level;
    def reset;
    def respond(pad: Pad);
    def finish(ending: Phase);
    def type_name(pad: Pad);
    def is_over -> bool;
    def advance(pad: Pad, dt: float);
    def tick(pad: Pad, dt: float);
    def drop_food;
    def new_jelly(order: int) -> Jelly;
    def feed;
    def sting;
    def check_growth;
}
