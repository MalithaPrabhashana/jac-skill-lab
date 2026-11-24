"""Lunch poll - server-side data layer.

Choices are stored as `Choice` nodes attached to `root`, so they persist
across restarts. `vote` and `tally` are the API the client calls via RPC.
"""

node Choice {
    has name: str,
        votes: int;
}

def:pub vote(name: str) -> int {
    trimmed = name.strip().lower();
    if trimmed == "" {
        return 0;
    }
    for c in [root -->][?:Choice] {
        if c.name == trimmed {
            c.votes = c.votes + 1;
            return c.votes;
        }
    }
    added = root ++> Choice(name=trimmed, votes=1);
    return added.votes;
}

def:pub tally -> list[Choice] {
    choices = [root -->][?:Choice];
    choices.sort(key=lambda (c: Choice) { c.name; });
    choices.sort(key=lambda (c: Choice) { c.votes; }, reverse=True);
    return choices;
}
