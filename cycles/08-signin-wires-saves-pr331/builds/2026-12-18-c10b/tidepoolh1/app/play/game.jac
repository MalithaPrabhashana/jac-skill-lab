"""The rules of a game: the fish, food, jellyfish, lives, levels, score, the screens and the best scores."""

import from random { uniform }

obj Pad {
    has left: bool = False,
        right: bool = False,
        up: bool = False,
        down: bool = False,
        pause_now: bool = False,
        enter_now: bool = False,
        backspace_now: bool = False,
        letter: int = 0;
}

obj Game {
    has fish: Fish = Fish(),
        foods: list[Food] = [],
        jellies: list[Jelly] = [],
        level: int = 1,
        score: int = 0,
        lives: int = 3,
        spawn_in: float = 0.0,
        hurt: float = 0.0,
        banner: float = 0.0,
        paused: bool = False,
        phase: str = "title",
        outcome: str = "over",
        name: str = "",
        best: list[Score] = [],
        today: str = "",
        dirty: bool = False;

    def load_scores(text: str);

    def scores_text -> str;

    def begin_run;

    def start_level(n: int);

    def advance(pad: Pad, dt: float);

    def type_name(pad: Pad);

    def end_run(outcome: str);

    def spawn_food(fall: float);

    def eat_food;

    def touch_jellies;

    def check_growth;
}
