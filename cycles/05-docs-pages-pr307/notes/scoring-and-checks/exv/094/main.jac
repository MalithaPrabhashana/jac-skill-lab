class Style {
    static has pattern: str = "%(message)s";

    def width -> int {
        return len(Style.pattern);
    }
}

glob width: int = Style().width();

with entry {
    print(width);
}
