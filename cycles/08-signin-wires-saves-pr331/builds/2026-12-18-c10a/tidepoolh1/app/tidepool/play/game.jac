"""The game's rules: the title, the play, the pause, the name entry and the ends of a run, and the scores it earns."""

glob SPAWN_EVERY: float = 0.9,
     GROWTH_PER_FOOD: float = 1.5,
     POINTS_PER_FOOD: int = 10,
     LIVES_AT_START: int = 3,
     HURT_PAUSE: float = 2.0,
     BANNER_TIME: float = 2.0,
     NAME_LETTERS: int = 3;

obj Game {
    has fish: Fish = Fish(),
        food: list[Food] = [],
        jellies: list[Jelly] = [],
        rng: Rng = Rng(),
        board: HighScores = HighScores(),
        today: str = "",
        name: str = "",
        ended_as: str = "over",
        score: int = 0,
        level: int = 1,
        lives: int = LIVES_AT_START,
        phase: str = "title",
        spawn_timer: float = 0.0,
        invulnerable: float = 0.0,
        banner: float = 0.0;

    def postinit;

    def advance(pad: Pad, dt: float);

    def reset;

    def finish(ended: str);

    def type_name(pad: Pad);

    def touching_jelly -> bool;

    def tide_comes;

    def spawn_jellies -> list[Jelly];

    def fish_visible -> bool;
}
