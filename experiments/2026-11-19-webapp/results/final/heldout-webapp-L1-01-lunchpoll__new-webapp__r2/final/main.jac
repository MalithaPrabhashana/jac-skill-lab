import from poll_store { Choice, vote, tally }

def:pub app -> JsxElement {
    has choices: list[Choice] = [],
        text: str = "";

    can with entry { load(); }

    async def load {
        choices = await tally();
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        await vote(text);
        text = "";
        await load();
    }

    <div>
        <form onSubmit={submit}>
            <input placeholder="Lunch idea" value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
            <button type="submit">Vote</button>
        </form>
        <ul>
            {[<li key={c.name}>{c.name + ": " + str(c.votes)}</li> for c in choices]}
        </ul>
    </div>
}
