import from store { set_job }

def:pub JobAssignForm(personId: str, onSaved: Callable[[], None]) -> JsxElement {
    has company: str = "",
        title: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        await set_job(personId, company, title);
        company = "";
        title = "";
        onSaved();
    }

    <form onSubmit={submit}>
        <input placeholder="Company" value={company}
            onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
        <input placeholder="Job title" value={title}
            onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
        <button type="submit">Save job</button>
    </form>
}
