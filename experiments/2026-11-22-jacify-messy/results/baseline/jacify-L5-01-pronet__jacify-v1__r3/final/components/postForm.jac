import from feed { add_post }

def PostForm(personId: str) -> JsxElement {
    has draft: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        await add_post(personId, draft);
        draft = "";
    }

    <form onSubmit={submit}>
        <input placeholder="Write a post" value={draft}
            onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}/>
        <button type="submit">Post</button>
    </form>
}
