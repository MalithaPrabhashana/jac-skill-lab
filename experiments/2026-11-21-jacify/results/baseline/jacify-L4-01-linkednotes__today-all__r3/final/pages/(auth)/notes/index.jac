import from "@jac/runtime" { Link }
import from store { NoteSummary, add_note, list_notes }
import from ai { ask }

def:pub NotesPage -> JsxPage {
    has notes: list[NoteSummary] = [],
        title: str = "",
        body: str = "",
        error: str = "",
        question: str = "",
        answer: str = "";

    async def refresh {
        notes = await list_notes();
    }

    can with entry {
        refresh();
    }

    async def on_add(e: any) {
        e.preventDefault();
        made = await add_note(title, body);
        if made is None {
            error = "Could not add note";
            return;
        }
        error = "";
        title = "";
        body = "";
        await refresh();
    }

    async def on_ask(e: any) {
        e.preventDefault();
        answer = await ask(question);
    }

    <div>
        <h1>Notes</h1>
        <form onSubmit={on_add}>
            <input
                placeholder="Title"
                value={title}
                onChange={lambda (e: any) { title = e.target.value; }}
            />
            <textarea
                placeholder="Body"
                value={body}
                onChange={lambda (e: any) { body = e.target.value; }}
            />
            <button type="submit">Add note</button>
        </form>
        {(<p>{error}</p>) if error else None}
        <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in notes
            ]}
        </ul>
        <form onSubmit={on_ask}>
            <input
                placeholder="Question"
                value={question}
                onChange={lambda (e: any) { question = e.target.value; }}
            />
            <button type="submit">Ask</button>
        </form>
        {(<p>{answer}</p>) if answer else None}
    </div>
}
