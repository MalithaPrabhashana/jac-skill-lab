import from "@jac/runtime" { Link }
import from store { add_note, list_notes, NoteSummary }
import from ai { ask }

def:pub NotesListPage -> JsxPage {
    has notes: list[NoteSummary] = [],
        title: str = "",
        body: str = "",
        addError: str = "",
        question: str = "",
        answer: str = "",
        loaded: bool = False;

    can with entry {
        if not loaded {
            loaded = True;
            refreshNotes();
        }
    }

    async def refreshNotes {
        freshNotes: list[NoteSummary] = [];
        freshNotes = await list_notes();
        notes = freshNotes;
    }

    async def handleAdd {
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

    async def handleAsk {
        ans: str = "";
        ans = await ask(question);
        answer = ans;
    }

    <div className="notes-page">
        <form>
            <input
                type="text"
                placeholder="Title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <textarea
                placeholder="Body"
                value={body}
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}
            />
            <button type="button" onClick={handleAdd}>Add note</button>
            {if addError { <p>{addError}</p> }}
        </form>

        <ul>
            {for n in notes {
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
            }}
        </ul>

        <form>
            <input
                type="text"
                placeholder="Question"
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="button" onClick={handleAsk}>Ask</button>
        </form>
        {if answer { <p>{answer}</p> }}
    </div>
}
