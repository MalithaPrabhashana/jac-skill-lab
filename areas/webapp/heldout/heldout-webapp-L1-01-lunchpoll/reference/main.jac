"""Lunch poll: a full-stack Jac app that tallies lunch votes."""

node Choice {
    has name: str,
        votes: int = 0;
}

def:pub vote(name: str) -> int {
    key = name.strip().lower();
    if key == "" {
        return 0;
    }
    for c in [root -->][?:Choice] {
        if c.name == key {
            c.votes += 1;
            return c.votes;
        }
    }
    root ++> Choice(name=key, votes=1);
    return 1;
}

def:pub tally() -> list[Choice] {
    found = [root -->][?:Choice];
    return sorted(found, key=lambda (c: Choice) -> tuple { (-c.votes, c.name); });
}

def:pub app -> JsxElement {
    has choices: list[Choice] = [],
        idea: str = "";

    can with entry {
        refresh();
    }

    async def refresh {
        choices = await tally();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        await vote(idea);
        idea = "";
        await refresh();
    }

    <div>
        <h1>Lunch poll</h1>
        <form onSubmit={submit}>
            <input
                value={idea}
                placeholder="Lunch idea"
                onChange={lambda (e: ChangeEvent) { idea = e.target.value; }}
            />
            <button type="submit">Vote</button>
        </form>
        <ul>
            {[<li key={c.name}>{c.name}: {c.votes}</li> for c in choices]}
        </ul>
    </div>
}
