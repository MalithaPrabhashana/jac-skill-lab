import from feed { add_post }

def:pub PostForm(personId: str, onPosted: Callable[[], None]) -> JsxElement {
    has draft: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        await add_post(personId, draft);
        draft = "";
        onPosted();
    }

    <form onSubmit={submit}>
        <input placeholder="Write a post" value={draft}
            onChange={lambda (e: ChangeEvent) { draft = e.target.value; }}/>
        <button type="submit">Post</button>
    </form>
}
