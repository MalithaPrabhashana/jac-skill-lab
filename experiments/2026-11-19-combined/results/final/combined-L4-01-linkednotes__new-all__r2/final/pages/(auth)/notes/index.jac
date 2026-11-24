import from "@jac/runtime" { Link, useNavigate, jacLogout }
import from store { NoteSummary, add_note, list_notes }
import from ai { ask }

def:pub NotesPage -> JsxPage {
    has notes: list[NoteSummary] = [],
        title: str = "",
        body: str = "",
        error: str = "",
        question: str = "",
        answer: str = "";

    nav = useNavigate();

    can with entry { load(); }

    async def load {
        notes = await list_notes();
    }

    async def addNote(e: FormEvent) {
        e.preventDefault();
        made: NoteSummary | None = None;
        made = await add_note(title, body);
        if made is None {
            error = "Could not add note";
            return;
        }
        error = "";
        title = "";
        body = "";
        await load();
    }

    async def askQuestion(e: FormEvent) {
        e.preventDefault();
        answer = await ask(question);
    }

    def logOut {
        jacLogout();
        nav("/login");
    }

    <div>
        <button onClick={lambda { logOut(); }}>Log out</button>
        <form onSubmit={addNote}>
            <input placeholder="Title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
            <textarea placeholder="Body" value={body}
                onChange={lambda (e: ChangeEvent) { body = e.target.value; }}/>
            <button type="submit">Add note</button>
        </form>
        {error and <p>{error}</p>}
        <ul>
            {[
                <li key={n.id}>
                    <Link to={"/notes/" + n.id}>{n.title}</Link>
                </li>
                for n in notes
            ]}
        </ul>
        <form onSubmit={askQuestion}>
            <input placeholder="Question" value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}/>
            <button type="submit">Ask</button>
        </form>
        {answer and <p>{answer}</p>}
    </div>
}
