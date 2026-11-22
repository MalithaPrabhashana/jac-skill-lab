import from catalog { add_resource }
import from components.text_field { TextField }

def:pub ResourceForm(topicId: str, onAdded: Callable[[], None]) -> JsxElement {
    has title: str = "",
        url: str = "",
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        ok: bool = False;
        ok = await add_resource(topicId, title, url);
        if not ok {
            error = "Could not add resource";
            return;
        }
        error = "";
        title = "";
        url = "";
        onAdded();
    }

    <>
        <form onSubmit={submit}>
            <TextField value={title} placeholder="Resource title" onChange={lambda (v: str) { title = v; }}/>
            <TextField value={url} placeholder="Resource URL" onChange={lambda (v: str) { url = v; }}/>
            <button type="submit">Add resource</button>
        </form>
        {error and <p>{error}</p>}
    </>
}
