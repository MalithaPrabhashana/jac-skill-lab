import from "@jac/runtime" { Link }
import from store { NoteSummary, add_note, list_notes }
import from ai { ask }

def:pub NotesIndex() -> JsxPage {
    has notes: list[NoteSummary] = [],
        title: str = "",
        body: str = "",
        addError: str = "",
        question: str = "",
        answer: str = "";

    can with entry {
        refreshNotes();
    }

    async def refreshNotes() -> None {
        notes = await list_notes();
    }

    async def handleAddNote() -> None {
        result: NoteSummary | None = None;
        result = await add_note(title, body);
        if result is None {
            addError = "Could not add note";
        } else {
            addError = "";
            title = "";
            body = "";
            await refreshNotes();
        }
    }

    async def handleAsk() -> None {
        answer = await ask(question);
    }

    <div>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handleAddNote(); }}>
            <input
                placeholder="Title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <input
                placeholder="Body"
                value={body}
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}
            />
            <button type="submit">Add note</button>
        </form>
        {if addError { <p>{addError}</p> }}
        <ul>
            {for n in notes {
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
            }}
        </ul>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handleAsk(); }}>
            <input
                placeholder="Question"
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="submit">Ask</button>
        </form>
        {if answer { <p>{answer}</p> }}
    </div>
}
