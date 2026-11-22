import from store { PersonSummary, list_people, connect }

def ConnectForm(personId: str, onConnected: Callable[[], None]) -> JsxElement {
    has target: str = "",
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        wanted = target.strip().lower();
        people: list[PersonSummary] = [];
        people = await list_people();
        found: PersonSummary | None = None;
        for p in people {
            if p.name.lower() == wanted {
                found = p;
            }
        }
        if found is None {
            error = "No such person";
            return;
        }
        await connect(personId, found.id);
        error = "";
        target = "";
        onConnected();
    }

    <>
        <form onSubmit={submit}>
            <input placeholder="Connect with" value={target}
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }}/>
            <button type="submit">Connect</button>
        </form>
        {error and <p>{error}</p>}
    </>
}
