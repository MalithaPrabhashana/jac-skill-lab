import from "@jac/runtime" { Link, useParams, useNavigate, jacLogout }
import from store { NoteView, NoteSummary, get_note, link, related, delete_note, list_notes }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTitle: str = "",
        linkError: str = "",
        insightSummary: str = "",
        insightTags: str = "",
        showInsight: bool = False;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        rel: list[str] = [];
        rel = await related(noteId, 2);
        relatedTitles = rel;
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        target = linkTitle.strip();
        if not target {
            return;
        }
        notes: list[NoteSummary] = [];
        notes = await list_notes();
        found: NoteSummary | None = None;
        for s in notes {
            if s.title.lower() == target.lower() {
                found = s;
            }
        }
        if found is None {
            linkError = "No such note";
            return;
        }
        linkError = "";
        await link(noteId, found.id);
        linkTitle = "";
        await load();
    }

    async def getInsight {
        ins: Insight | None = None;
        ins = await note_insight(noteId);
        if ins is not None {
            insightSummary = ins.summary;
            insightTags = ", ".join(ins.tags);
            showInsight = True;
        }
    }

    async def doDelete {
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
        </div>}
        <form onSubmit={addLink}>
            <input placeholder="Link to" value={linkTitle}
                onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}/>
            <button type="submit">Add link</button>
        </form>
        {linkError and <p>{linkError}</p>}
        <button onClick={lambda { getInsight(); }}>Get insight</button>
        {showInsight and <p>{insightSummary}</p>}
        {showInsight and <p>Tags: {insightTags}</p>}
        <button onClick={lambda { doDelete(); }}>Delete note</button>
    </div>
}
