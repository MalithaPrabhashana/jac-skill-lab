import from .poll { Choice, vote, tally }

def:pub app -> JsxElement {
    has lunch_input: str = "";
    has choices: list[Choice] = [];

    async def refresh {
        choices = await tally();
    }

    can with entry {
        refresh();
    }

    def handle_change(e: ChangeEvent) {
        lunch_input = e.target.value;
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        await vote(lunch_input);
        lunch_input = "";
        await refresh();
    }

    <div>
        <form onSubmit={handle_submit}>
            <input
                type="text"
                placeholder="Lunch idea"
                value={lunch_input}
                onChange={handle_change}
            />
            <button type="submit">Vote</button>
        </form>
        <div>
            {for c in choices {
                <div key={jid(c)}>{f"{c.name}: {c.votes}"}</div>
            }}
        </div>
    </div>
}
