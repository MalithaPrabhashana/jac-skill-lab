node Choice {
    has name: str,
        votes: int = 0;
}

def:pub vote(name: str) -> int {
    cleaned = name.strip().lower();
    if not cleaned {
        return 0;
    }
    for c in [root -->][?:Choice] {
        if c.name == cleaned {
            c.votes += 1;
            return c.votes;
        }
    }
    made: Choice = root ++> Choice(name=cleaned, votes=1);
    return made.votes;
}

def:pub tally() -> list[Choice] {
    choices = [root -->][?:Choice];
    return sorted(choices, key=lambda (c: Choice) -> tuple[int, str] { return (-c.votes, c.name); });
}
