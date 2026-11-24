import from catalog { TopicSummary, list_topics }
import from paths { add_prerequisite }
import from components.text_field { TextField }

def:pub PrerequisiteForm(topicId: str, onAdded: Callable[[], None]) -> JsxElement {
    has target: str = "",
        error: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        wanted = target.strip().lower();
        all: list[TopicSummary] = [];
        all = await list_topics();
        found: TopicSummary | None = None;
        for t in all {
            if t.name.lower() == wanted {
                found = t;
            }
        }
        if found is None {
            error = "No such topic";
            return;
        }
        ok: bool = False;
        ok = await add_prerequisite(topicId, found.id);
        if not ok {
            error = "Could not add prerequisite";
            return;
        }
        error = "";
        target = "";
        onAdded();
    }

    <>
        <form onSubmit={submit}>
            <TextField value={target} placeholder="Requires" onChange={lambda (v: str) { target = v; }}/>
            <button type="submit">Add prerequisite</button>
        </form>
        {error and <p>{error}</p>}
    </>
}
