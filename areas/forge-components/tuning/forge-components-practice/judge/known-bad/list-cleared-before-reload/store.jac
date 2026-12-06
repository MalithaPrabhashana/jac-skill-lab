"""Players on the user's root, for the game night roster. Scores live on the page, not here."""

node Player {
    has name: str;
}

obj PlayerSummary {
    has id: str = "",
        name: str = "";
}

def:protect add_player(name: str) -> PlayerSummary | None {
    clean = name.strip();
    if clean == "" {
        return None;
    }
    made = root ++> Player(name=clean);
    return PlayerSummary(id=jid(made), name=clean);
}

def:protect list_players -> list[PlayerSummary] {
    return [PlayerSummary(id=jid(p), name=p.name) for p in [root -->][?:Player]];
}
