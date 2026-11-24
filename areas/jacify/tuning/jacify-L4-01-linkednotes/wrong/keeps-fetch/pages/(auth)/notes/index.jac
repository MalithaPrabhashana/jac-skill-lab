import from "@jac/runtime" { Link }
import from store { NoteSummary, add_note, list_notes }

def:pub NotesPage -> JsxPage {
    has notes: list[NoteSummary] = [],
        title: str = "",
        body: str = "",
        error: str = "",
        question: str = "",
        reply: str = "";

    can with entry {
        load();
    }

    async def load {
        notes = await list_notes();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: NoteSummary | None = None;
        made = await add_note(title, body);
        if made is None {
            error = "Could not add note";
            return;
        }
        error = "";
        title = "";
        body = "";
        await load();
    }

    async def send(e: FormEvent) {
        e.preventDefault();
        token: any = localStorage.getItem("jac_token");
        resp: any = await fetch(
            "/function/ask",
            {
                "method": "POST",
                "headers": {"Content-Type": "application/json", "Authorization": f"Bearer {token}"},
                "body": JSON.stringify({"question": question})
            }
        );
        data: any = await resp.json();
        reply = data["data"]["result"];
    }

    <div>
        <h1>My notes</h1>
        <form onSubmit={add}>
            <input
                value={title}
                placeholder="Title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <textarea
                value={body}
                placeholder="Body"
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}
            />
            <button type="submit">Add note</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[<li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li> for n in notes]}
        </ul>
        <form onSubmit={send}>
            <input
                value={question}
                placeholder="Question"
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="submit">Ask</button>
        </form>
        {<p>{reply}</p> if reply else None}
    </div>
}
