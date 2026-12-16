"""The game's state from title to high score: fish, food, jellyfish, lives, levels, and the one advance(pad, dt)."""

enum Phase {
    TITLE,
    PLAYING,
    PAUSED,
    NAMING,
    OVER,
    WON,
}

obj Game {
    has fish: Fish = Fish(),
        foods: list[Food] = [],
        jellies: list[Jelly] = [],
        score: int = 0,
        eaten: int = 0,
        lives: int = START_LIVES,
        level: int = 1,
        guard: float = 0.0,
        tide: float = 0.0,
        clock: float = 0.0,
        shown: float = 0.0,
        food_wait: float = 0.5,
        phase: Phase = Phase.TITLE,
        won: bool = False,
        name: str = "",
        rank: int = -1,
        today: str = "",
        board: Board = Board(),
        board_path: str = "",
        chance: Chance = Chance();

    def advance(pad: Pad, dt: float);
    def begin;
    def swim(pad: Pad, dt: float);
    def finish(won: bool);
    def type_name(pad: Pad);
    def tune -> Tune;
    def drop_food;
    def add_jelly(anywhere: bool);
    def fill_jellies(anywhere: bool);
    def eat;
    def sting;
    def rise;
}

glob GROW_BY: float = 1.2,
     FOOD_POINTS: int = 10,
     LEVEL_POINTS: int = 100,
     NAME_LENGTH: int = 3;
