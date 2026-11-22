import from store { PersonSummary, list_people, connect }

def:pub ConnectForm(personId: str, onConnected: Callable[[], None]) -> JsxElement {
    has target: str = "",
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        wanted = target.strip().lower();
        all: list[PersonSummary] = [];
        all = await list_people();
        found: PersonSummary | None = None;
        for p in all {
            if p.name.lower() == wanted {
                found = p;
                break;
            }
        }
        if found is None {
            error = "No such person";
            return;
        }
        ok: bool = False;
        ok = await connect(personId, found.id);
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
