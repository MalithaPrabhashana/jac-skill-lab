import from "@jac/runtime" { Link, useParams, useNavigate, jacLogout }
import from store { NoteView, NoteSummary, get_note, list_notes, link, delete_note, related }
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
        error = "";
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        all: list[NoteSummary] = [];
        all = await list_notes();
        targetId: str | None = None;
        for n in all {
            if n.title.lower() == linkTitle.strip().lower() {
                targetId = n.id;
            }
        }
        if targetId is None {
            error = "No such note";
            return;
        }
        error = "";
        linkTitle = "";
        await link(noteId, targetId);
        await load();
    }

    async def getInsight {
        insight: Insight | None = None;
        insight = await note_insight(noteId);
        if insight is None {
            return;
        }
        insightSummary = insight.summary;
        insightTags = ", ".join(insight.tags);
    }

    async def removeNote {
        await delete_note(noteId);
        nav("/notes");
    }

    <div>
        <button onClick={lambda { jacLogout(); nav("/login"); }}>Log out</button>
        <Link to="/notes">All notes</Link>
        {note and <div>
            <h1>{note.title}</h1>
            <p>{note.body}</p>
            <h3>Links to</h3>
            <ul>
                {[<li key={n.id}><Link to={"/notes/" + n.id}>{n.title}</Link></li> for n in note.links_out]}
            </ul>
            <h3>Linked from</h3>
            <ul>
                {[<li key={n.id}><Link to={"/notes/" + n.id}>{n.title}</Link></li> for n in note.backlinks]}
            </ul>
            <p>{"Related: " + (", ".join(relatedTitles) if len(relatedTitles) > 0 else "none")}</p>
        </div>}
        <form onSubmit={addLink}>
            <input placeholder="Link to" value={linkTitle}
                onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}/>
            <button type="submit">Add link</button>
        </form>
        {error and <p>{error}</p>}
        <button onClick={lambda { getInsight(); }}>Get insight</button>
        {insightSummary and <div>
            <p>{insightSummary}</p>
            <p>{"Tags: " + insightTags}</p>
        </div>}
        <button onClick={lambda { removeNote(); }}>Delete note</button>
    </div>
}
