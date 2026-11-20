import from "@jac/runtime" { Link }
import from store { NoteSummary, add_note, list_notes }
import from ai { ask }

def:pub NotesPage() -> JsxPage {
    has notes: list[NoteSummary] = [],
        title: str = "",
        body: str = "",
        error: str = "",
        question: str = "",
        answer: str = "";

    can with entry { loadNotes(); }

    async def loadNotes -> None {
        result: list[NoteSummary] = [];
        result = await list_notes();
        notes = result;
    }

    async def handleAdd -> None {
        added: NoteSummary | None = None;
        added = await add_note(title, body);
        if added is None {
            error = "Could not add note";
        } else {
            error = "";
            title = "";
            body = "";
            await loadNotes();
        }
    }

    async def handleAsk -> None {
        result: str = "";
        result = await ask(question);
        answer = result;
    }

    <div>
        <form>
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
            <button type="button" onClick={handleAdd}>Add note</button>
        </form>
        {if error { <p>{error}</p> }}
        <ul>
            {for n in notes {
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
            }}
        </ul>
        <form>
            <input
                placeholder="Question"
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="button" onClick={handleAsk}>Ask</button>
        </form>
        {if answer { <p>{answer}</p> }}
    </div>
}
