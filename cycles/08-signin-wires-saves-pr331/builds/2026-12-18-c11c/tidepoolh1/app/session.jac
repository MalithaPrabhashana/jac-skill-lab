"""The screens of a visit: the title, a game being played or paused, the initials for a high score, and the end."""

obj Press {
    has enter: bool = False,
        pause: bool = False,
        backspace: bool = False,
        letters: str = "";
}

obj Session {
    has screen: str = "title",
        ending: str = "over",
        game: Game = Game(),
        table: list[Score] = [],
        initials: str = "",
        changed: bool = False;

    def update(pad: Pad, press: Press, dt: float, today: str);

    def finish;

    def type_initials(press: Press, today: str);
}
