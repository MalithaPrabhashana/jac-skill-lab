import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteView, NoteSummary, get_note, delete_note, link, related, list_notes }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTitle: str = "",
        error: str = "",
        insightSummary: str = "",
        insightTags: str = "";

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        rel: list[str] = [];
        rel = await related(noteId, 2);
        relatedTitles = rel;
        insightSummary = "";
        insightTags = "";
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        notes: list[NoteSummary] = [];
        notes = await list_notes();
        target: NoteSummary | None = None;
        for n in notes {
            if n.title.lower() == linkTitle.strip().lower() {
                target = n;
            }
        }
        if target is None {
            error = "No such note";
            return;
        }
        ok: bool = False;
        ok = await link(noteId, target.id);
        if not ok {
            error = "No such note";
            return;
        }
        error = "";
        linkTitle = "";
        await load();
    }

    async def getInsight {
        ins: Insight | None = None;
        ins = await note_insight(noteId);
        if ins is not None {
            insightSummary = ins.summary;
            insightTags = ", ".join(ins.tags);
        }
    }

    async def doDelete {
        await delete_note(noteId);
        nav("/notes");
    }

    <div>
        <Link to="/notes">All notes</Link>
        {note and <div>
            <h1>{note.title}</h1>
            <p>{note.body}</p>
            <h2>Links to</h2>
            <ul>
                {[<li key={n.id}><Link to={"/notes/" + n.id}>{n.title}</Link></li> for n in note.links_out]}
            </ul>
            <h2>Linked from</h2>
            <ul>
                {[<li key={n.id}><Link to={"/notes/" + n.id}>{n.title}</Link></li> for n in note.backlinks]}
            </ul>
            <p>Related: {", ".join(relatedTitles) if len(relatedTitles) > 0 else "none"}</p>
            <form onSubmit={addLink}>
                <input placeholder="Link to" value={linkTitle}
                    onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}/>
                <button type="submit">Add link</button>
            </form>
            {error and <p>{error}</p>}
            <button onClick={lambda { getInsight(); }}>Get insight</button>
            {insightSummary and <p>{insightSummary}</p>}
            {insightTags and <p>Tags: {insightTags}</p>}
            <button onClick={lambda { doDelete(); }}>Delete note</button>
        </div>}
    </div>
}
