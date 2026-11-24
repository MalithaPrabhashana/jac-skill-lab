"""Linked notes - the notes list page."""

import from "@jac/runtime" { Link, Navigate, useNavigate, jacIsLoggedIn, jacLogout }
import from store { NoteSummary, add_note, list_notes }
import from ai { ask }

def:pub NotesPage -> JsxPage {
    has notes: list[NoteSummary] = [],
        title: str = "",
        body: str = "",
        addError: str = "",
        question: str = "",
        answer: str = "";

    nav = useNavigate();

    async def loadNotes {
        notes = await list_notes();
    }

    can with entry {
        if jacIsLoggedIn() {
            loadNotes();
        }
    }

    async def handleAdd(e: FormEvent) {
        e.preventDefault();
        result: NoteSummary | None = None;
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

    async def handleAsk(e: FormEvent) {
        e.preventDefault();
        answer = await ask(question);
    }

    def handleLogout {
        jacLogout();
        nav("/login");
    }

    if not jacIsLoggedIn() {
        return <Navigate to="/login" replace={True} />;
    }

    <div style={{"maxWidth": "600px", "margin": "2rem auto", "fontFamily": "system-ui"}}>
        <button onClick={handleLogout}>Log out</button>
        <h1>My Notes</h1>
        <form onSubmit={handleAdd} style={{"marginBottom": "1rem"}}>
            <input
                placeholder="Title"
                value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <textarea
                placeholder="Body"
                value={body}
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}
            ></textarea>
            <button type="submit">Add note</button>
        </form>
        {addError and <p style={{"color": "red"}}>{addError}</p>}
        <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in notes
            ]}
        </ul>
        <form onSubmit={handleAsk} style={{"marginTop": "1.5rem"}}>
            <input
                placeholder="Question"
                value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
            />
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </div>
}
