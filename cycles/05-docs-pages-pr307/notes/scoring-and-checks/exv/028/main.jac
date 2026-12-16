# expect: E2018 x2
enum Mood {
    HAPPY,
    SAD,
}

obj Desk {
    def look(word: str) -> str {
        return word;
    }
}

sem Mood.CALM = "Mood has no member of this name.";
sem Desk.look.page = "look has no parameter of this name.";
