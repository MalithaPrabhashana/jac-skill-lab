import from openings { JobSummary, add_job }

def:pub JobForm(onAdded: Callable[[], None]) -> JsxElement {
    has title: str = "",
        company: str = "",
        description: str = "",
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        made: JobSummary | None = None;
        made = await add_job(title, company, description);
        if made is None {
            error = "Could not add job";
            return;
        }
        error = "";
        title = "";
        company = "";
        description = "";
        onAdded();
    }

    <>
        <form onSubmit={submit}>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <input placeholder="Company" value={company}
                onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
            <input placeholder="Description" value={description}
                onChange={lambda (e: ChangeEvent) { description = e.target.value; }}/>
            <button type="submit">Add job</button>
        </form>
        {error and <p>{error}</p>}
    </>
}
