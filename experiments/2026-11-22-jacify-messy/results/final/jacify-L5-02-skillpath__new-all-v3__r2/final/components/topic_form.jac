import from catalog { TopicSummary, add_topic }
import from components.text_field { TextField }

def:pub TopicForm(onAdded: Callable[[], None]) -> JsxElement {
    has name: str = "",
        summary: str = "",
        hours: str = "",
        tags: str = "",
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        clean = hours.strip();
        h: int = 0;
        if clean != "" {
            h = int(clean) if clean.isdigit() else -1;
        }
        made: TopicSummary | None = None;
        made = await add_topic(name, summary, h, tags.split(","));
        if made is None {
            error = "Could not add topic";
            return;
        }
        error = "";
        name = "";
        summary = "";
        hours = "";
        tags = "";
        onAdded();
    }

    <>
        <form onSubmit={submit}>
            <TextField value={name} placeholder="Name" onChange={lambda (v: str) { name = v; }}/>
            <TextField value={summary} placeholder="Summary" onChange={lambda (v: str) { summary = v; }}/>
            <TextField value={hours} placeholder="Hours" onChange={lambda (v: str) { hours = v; }}/>
            <TextField value={tags} placeholder="Tags" onChange={lambda (v: str) { tags = v; }}/>
            <button type="submit">Add topic</button>
        </form>
        {error and <p>{error}</p>}
    </>
}
