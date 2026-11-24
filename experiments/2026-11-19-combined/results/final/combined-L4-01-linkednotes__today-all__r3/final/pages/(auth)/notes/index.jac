import from "@jac/runtime" { Link }
import from ..logout_button { LogoutButton }
import from store { NoteSummary, add_note, list_notes }
import from ai { ask }

def:pub NotesPage -> JsxPage {
    has notes: list[NoteSummary] = [];
    has title: str = "";
    has body: str = "";
    has add_error: bool = False;
    has question: str = "";
    has answer: str = "";

    async def refresh_notes {
        fetched: list[NoteSummary] = [];
        fetched = await list_notes();
        notes = fetched;
    }

    can with entry {
        refresh_notes();
    }

    async def handle_add(e: FormEvent) {
        e.preventDefault();
        result: NoteSummary | None = None;
        result = await add_note(title, body);
        if result is None {
            add_error = True;
        } else {
            add_error = False;
            title = "";
            body = "";
            await refresh_notes();
        }
    }

    async def handle_ask(e: FormEvent) {
        e.preventDefault();
        result: str = "";
        result = await ask(question);
        answer = result;
    }

    <div>
        <LogoutButton />
        <form onSubmit={handle_add}>
            <input
                type="text"
                placeholder="Title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <input
                type="text"
                placeholder="Body"
                value={body}
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}
            />
            <button type="submit">Add note</button>
        </form>
        {add_error and <p>Could not add note</p>}
        <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in notes
            ]}
        </ul>
        <form onSubmit={handle_ask}>
            <input
                type="text"
                placeholder="Question"
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </div>
}
