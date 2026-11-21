"""The notes list: add a note, browse notes, ask a question."""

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

    can with entry {
        refresh();
    }

    async def refresh -> None;
    async def onAdd(e: FormEvent) -> None;
    async def onAsk(e: FormEvent) -> None;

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
        {if error { <p>{error}</p> }}
        <ul>
            {for n in notes {
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
            }}
        </ul>
        <form onSubmit={onAsk}>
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
