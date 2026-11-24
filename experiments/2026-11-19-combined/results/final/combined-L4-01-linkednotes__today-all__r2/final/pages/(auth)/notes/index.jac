import from "@jac/runtime" { Link }
import from store { NoteSummary, add_note, list_notes }
import from ai { ask }

def:pub NotesPage() -> JsxPage {
    has notes: list[NoteSummary] = [];
    has title: str = "";
    has body: str = "";
    has addError: str = "";
    has question: str = "";
    has answer: str = "";

    can with entry { loadNotes(); }

    async def loadNotes() {
        notes = await list_notes();
    }

    def handle_title_change(e: ChangeEvent) {
        title = e.target.value;
    }

    def handle_body_change(e: ChangeEvent) {
        body = e.target.value;
    }

    async def handle_add_submit(e: any) {
        e.preventDefault();
        result = await add_note(title, body);
        if result is None {
            addError = "Could not add note";
        } else {
            addError = "";
            title = "";
            body = "";
            await loadNotes();
        }
    }

    def handle_question_change(e: ChangeEvent) {
        question = e.target.value;
    }

    async def handle_ask_submit(e: any) {
        e.preventDefault();
        answer = await ask(question);
    }

    <div>
        <form onSubmit={handle_add_submit}>
            <input placeholder="Title" value={title} onChange={handle_title_change} />
            <input placeholder="Body" value={body} onChange={handle_body_change} />
            <button type="submit">Add note</button>
        </form>
        {if addError != "" { <p>{addError}</p> }}
        <ul>
            {for n in notes { <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li> }}
        </ul>
        <form onSubmit={handle_ask_submit}>
            <input placeholder="Question" value={question} onChange={handle_question_change} />
            <button type="submit">Ask</button>
        </form>
        <p>{answer}</p>
    </div>
}
