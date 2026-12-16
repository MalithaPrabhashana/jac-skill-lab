"""The screens around a game: title, playing, paused, entering a name, game over and won, and the high scores."""

enum Screen {
    TITLE,
    PLAYING,
    PAUSED,
    NAMING,
    OVER,
    WON,
}

obj Arcade {
    has scores: Scores = Scores(),
        save_path: str = "",
        today: str = "",
        screen: Screen = Screen.TITLE,
        game: Game = Game(),
        name: str = "",
        won: bool = False,
        rank: int = -1,
        clock: float = 0.0;

    def advance(pad: Pad, dt: float);
    def start_game;
    def finish;
    def type_name(pad: Pad);
    def store_name;
}
