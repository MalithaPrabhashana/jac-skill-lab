"""Lunch poll - server-side data layer."""

node Choice {
    has name: str,
        votes: int = 0;
}

def:pub vote(name: str) -> int {
    cleaned = name.strip().lower();
    if cleaned == "" {
        return 0;
    }
    for c in [root -->][?:Choice] {
        if c.name == cleaned {
            c.votes = c.votes + 1;
            return c.votes;
        }
    }
    choice = root ++> Choice(name=cleaned, votes=1);
    return choice.votes;
}

def:pub tally -> list[Choice] {
    choices = [root -->][?:Choice];
    choices.sort(key=lambda (c: Choice) { c.name; });
    choices.sort(key=lambda (c: Choice) { c.votes; }, reverse=True);
    return choices;
}
