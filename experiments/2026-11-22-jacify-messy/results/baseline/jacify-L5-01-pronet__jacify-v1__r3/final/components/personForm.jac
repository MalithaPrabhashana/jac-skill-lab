import from store { PersonSummary, add_person }

def PersonForm(onAdded: Callable[[], None]) -> JsxElement {
    has name: str = "",
        headline: str = "",
        skills: str = "",
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        made: PersonSummary | None = None;
        made = await add_person(name, headline, skills.split(","));
        if made is None {
            error = "Could not add person";
            return;
        }
        error = "";
        name = "";
        headline = "";
        skills = "";
        onAdded();
    }

    <>
        <form onSubmit={submit}>
            <input placeholder="Name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Headline" value={headline}
                onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
            <input placeholder="Skills" value={skills}
                onChange={lambda (e: ChangeEvent) { skills = e.target.value; }}/>
            <button type="submit">Add person</button>
        </form>
        {error and <p>{error}</p>}
    </>
}
