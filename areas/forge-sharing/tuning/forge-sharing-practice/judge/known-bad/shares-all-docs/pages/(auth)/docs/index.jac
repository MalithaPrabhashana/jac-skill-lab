import from "@jac/runtime" { Link }
import from store { DocSummary, add_doc, list_docs }

def:pub DocsPage -> JsxPage {
    has docs: list[DocSummary] = [],
        title: str = "",
        body: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        docs = await list_docs();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: DocSummary | None = None;
        made = await add_doc(title, body);
        if made is None {
            error = "Could not add document";
            return;
        }
        error = "";
        title = "";
        body = "";
        await load();
    }

    <div>
        <h1>My documents</h1>
        <form onSubmit={add}>
            <input
                value={title}
                placeholder="Title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <textarea
                value={body}
                placeholder="Text"
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}
            />
            <button type="submit">Add document</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={d.id}><Link to={f"/docs/{d.id}"}>{d.title}</Link></li> for d in docs]}
        </ul>
    </div>
}
