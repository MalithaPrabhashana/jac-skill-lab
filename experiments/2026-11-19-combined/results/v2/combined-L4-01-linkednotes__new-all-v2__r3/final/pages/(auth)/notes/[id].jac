import from "@jac/runtime" { Link, useParams, useNavigate, jacLogout }
import from store { NoteView, NoteSummary, get_note, delete_note, link, related, list_notes }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTo: str = "",
        linkError: str = "",
        insight: Insight | None = None;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        relatedTitles = await related(noteId, 2);
        insight = None;
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        wanted = linkTo.strip().lower();
        notes: list[NoteSummary] = [];
        notes = await list_notes();
        target: NoteSummary | None = None;
        for n in notes {
            if n.title.lower() == wanted {
                target = n;
            }
        }
        if target is None {
            linkError = "No such note";
            return;
        }
        linkError = "";
        linkTo = "";
        await link(noteId, target.id);
        await load();
    }

    async def getInsight {
        insight = await note_insight(noteId);
    }

    async def deleteNote {
        await delete_note(noteId);
        nav("/notes");
    }

    def logOut {
        jacLogout();
        nav("/login");
    }

    <div>
        <button onClick={lambda { logOut(); }}>Log out</button>
        <Link to="/notes">All notes</Link>
        {note and <div>
            <h1>{note.title}</h1>
            <p>{note.body}</p>
            <h2>Links to</h2>
            <ul>
                {[
                    <li key={s.id}><Link to={"/notes/" + s.id}>{s.title}</Link></li>
                    for s in note.links_out
                ]}
            </ul>
            <h2>Linked from</h2>
            <ul>
                {[
                    <li key={s.id}><Link to={"/notes/" + s.id}>{s.title}</Link></li>
                    for s in note.backlinks
                ]}
            </ul>
            <p>Related: {", ".join(relatedTitles) if relatedTitles else "none"}</p>
            <form onSubmit={addLink}>
                <input placeholder="Link to" value={linkTo}
                    onChange={lambda (e: ChangeEvent) { linkTo = e.target.value; }}/>
                <button type="submit">Add link</button>
            </form>
            {linkError and <p>{linkError}</p>}
            <button onClick={lambda { getInsight(); }}>Get insight</button>
            {insight and <div>
                <p>{insight.summary}</p>
                <p>Tags: {", ".join(insight.tags)}</p>
            </div>}
            <button onClick={lambda { deleteNote(); }}>Delete note</button>
        </div>}
    </div>
}
