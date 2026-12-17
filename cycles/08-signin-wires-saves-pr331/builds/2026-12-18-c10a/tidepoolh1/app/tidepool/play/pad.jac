"""The keys pressed or held this frame, as the rules read them: no window, so tests can press keys by making one."""

obj Pad {
    has left: bool = False,
        right: bool = False,
        up: bool = False,
        down: bool = False,
        start: bool = False,
        pause: bool = False,
        backspace: bool = False,
        typed: str = "";
}
