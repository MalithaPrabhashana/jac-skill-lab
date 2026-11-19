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
    made = root ++> Choice(name=cleaned, votes=1);
    return made.votes;
}

def:pub tally -> list[Choice] {
    choices = [root -->][?:Choice];
    result: list[Choice] = [];
    for c in choices {
        pos = len(result);
        i = 0;
        while i < len(result) {
            if c.votes > result[i].votes or (c.votes == result[i].votes and c.name < result[i].name) {
                pos = i;
                break;
            }
            i += 1;
        }
        result.insert(pos, c);
    }
    return result;
}
