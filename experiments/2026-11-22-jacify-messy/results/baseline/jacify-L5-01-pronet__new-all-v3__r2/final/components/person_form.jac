import from store { PersonSummary, add_person }

def:pub PersonForm(onAdded: Callable[[], None]) -> JsxElement {
    has name: str = "",
        headline: str = "",
        skillsText: str = "",
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        made: PersonSummary | None = None;
        made = await add_person(name, headline, skillsText.split(","));
        if made is None {
            error = "Could not add person";
            return;
        }
        error = "";
        name = "";
        headline = "";
        skillsText = "";
        onAdded();
    }

    <>
        <form onSubmit={submit}>
            <input placeholder="Name" value={name}
                onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
            <input placeholder="Headline" value={headline}
                onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
            <input placeholder="Skills" value={skillsText}
                onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
            <button type="submit">Add person</button>
        </form>
        {error and <p>{error}</p>}
    </>
}
