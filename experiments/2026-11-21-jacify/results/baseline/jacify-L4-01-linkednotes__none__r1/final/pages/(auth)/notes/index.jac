import from store { NoteSummary, add_note, list_notes }
import from ai { ask }
import from jaclang.client.client_runtime { Link }

def:pub page -> JsxPage {
    has notes: list[NoteSummary] = [],
        title: str = "",
        body: str = "",
        error: str = "",
        question: str = "",
        answer: str = "";

    can with entry {
        refresh();
    }

    async def refresh -> None {
        notes = await list_notes();
    }

    async def onAdd(e: FormEvent) -> None {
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

    async def onAsk(e: FormEvent) -> None {
        e.preventDefault();
        answer = await ask(question);
    }

    <div>
        <h1>Notes</h1>
        <form onSubmit={onAdd}>
            <input
                placeholder="Title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <textarea
                placeholder="Body"
                value={body}
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}
            />
            <button type="submit">Add note</button>
        </form>
        {(<p>{error}</p>) if error else None}
        <ul>
            {[
                <li key={n.id}>
                    <Link to={f"/notes/{n.id}"}>{n.title}</Link>
                </li>
                for n in notes
            ]}
        </ul>
        <form onSubmit={onAsk}>
            <input
                placeholder="Question"
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="submit">Ask</button>
        </form>
        {(<p>{answer}</p>) if answer else None}
    </div>
}
