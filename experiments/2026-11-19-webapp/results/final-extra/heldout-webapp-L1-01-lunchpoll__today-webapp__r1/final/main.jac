import from .poll { Choice, vote, tally }

def:pub app -> JsxElement {
    has text: str = "", choices: list[Choice] = [];

    can with entry {
        loadTally();
    }

    async def loadTally {
        result = await tally();
        choices = result;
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
                placeholder="Lunch idea"
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
            />
            <button type="submit">Vote</button>
        </form>
        <ul>
            {[<li key={jid(c)}>{f"{c.name}: {c.votes}"}</li> for c in choices]}
        </ul>
    </div>
}
