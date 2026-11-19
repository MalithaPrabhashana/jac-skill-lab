"""Lunch poll - entry point."""

import from .poll { Choice, vote, tally }

def:pub app -> JsxElement {
    has choices: list[Choice] = [],
        text: str = "";

    can with entry {
        loadTally();
    }

    async def loadTally {
        choices = await tally();
    }

    async def handleSubmit(e: FormEvent) {
        e.preventDefault();
        await vote(text);
        text = "";
        await loadTally();
    }

    <div>
        <form onSubmit={handleSubmit}>
            <input
                type="text"
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                placeholder="Lunch idea"
            />
            <button type="submit">Vote</button>
        </form>
        <ul>
            {[
                <li key={idx}>{f"{c.name}: {c.votes}"}</li>
                for (idx, c) in enumerate(choices)
            ]}
        </ul>
    </div>
}
