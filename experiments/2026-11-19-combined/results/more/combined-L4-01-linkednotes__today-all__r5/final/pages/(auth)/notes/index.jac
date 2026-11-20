"""Notes list page: add notes, link to each one, ask a question."""

import from "@jac/runtime" { Link }
import from store { NoteSummary, add_note, list_notes }
import from ai { ask }

def:pub NotesPage -> JsxPage {
    has notes: list[NoteSummary] = [];
    has title: str = "";
    has body: str = "";
    has add_error: str = "";
    has question: str = "";
    has answer: str = "";
    has loaded: bool = False;

    async def refresh_notes {
        fetched: list[NoteSummary] = [];
        fetched = await list_notes();
        notes = fetched;
    }

    can with entry {
        if not loaded {
            loaded = True;
            refresh_notes();
        }
    }

    async def handle_add(e: FormEvent) {
        e.preventDefault();
        created: NoteSummary | None = None;
        created = await add_note(title, body);
        if created is None {
            add_error = "Could not add note";
        } else {
            add_error = "";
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
        <form onSubmit={handle_add}>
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
        {<p>{add_error}</p> if add_error else None}
        <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in notes
            ]}
        </ul>
        <form onSubmit={handle_ask}>
            <input
                placeholder="Question"
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="submit">Ask</button>
        </form>
        {<p>{answer}</p> if answer else None}
    </div>
}
