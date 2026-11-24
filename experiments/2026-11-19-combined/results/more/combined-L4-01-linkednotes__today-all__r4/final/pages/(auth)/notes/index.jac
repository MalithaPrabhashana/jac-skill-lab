import from "@jac/runtime" { Link }
import from store { NoteSummary, add_note, list_notes }
import from ai { ask }

def:pub NotesPage -> JsxPage {
    has notes: list[NoteSummary] = [],
        title: str = "",
        body: str = "",
        addError: str = "",
        question: str = "",
        answer: str = "",
        loaded: bool = False;

    async def refresh {
        result: list[NoteSummary] = [];
        result = await list_notes();
        notes = result;
    }

    async def handleAdd -> None {
        result: NoteSummary | None = None;
        result = await add_note(title, body);
        if result is None {
            addError = "Could not add note";
            return;
        }
        addError = "";
        title = "";
        body = "";
        await refresh();
    }

    async def handleAsk {
        result: str = "";
        result = await ask(question);
        answer = result;
    }

    can with entry {
        if not loaded {
            loaded = True;
            refresh();
        }
    }

    <div>
        <form>
            <input placeholder="Title" value={title} onChange={lambda (e: ChangeEvent) { title = e.target.value; }} />
            <input placeholder="Body" value={body} onChange={lambda (e: ChangeEvent) { body = e.target.value; }} />
            <button type="button" onClick={handleAdd}>Add note</button>
        </form>
        {if addError {
            <p>{addError}</p>
        }}
        <ul>
            {for n in notes {
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
            }}
        </ul>
        <form>
            <input placeholder="Question" value={question} onChange={lambda (e: ChangeEvent) { question = e.target.value; }} />
            <button type="button" onClick={handleAsk}>Ask</button>
        </form>
        {if answer {
            <p>{answer}</p>
        }}
    </div>
}
