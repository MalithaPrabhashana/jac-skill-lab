import from store { NoteSummary, NoteView, list_notes, get_note, delete_note, link, related }
import from ai { Insight, note_insight }
import from "@jac/runtime" { Link, useParams, useNavigate }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTitle: str = "",
        linkError: str = "",
        insight: Insight | None = None;

    params = useParams();
    noteId = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        rel: list[str] = [];
        rel = await related(noteId, 2);
        relatedTitles = rel;
        insight = None;
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        allNotes: list[NoteSummary] = [];
        allNotes = await list_notes();
        target: NoteSummary | None = None;
        wanted = linkTitle.strip().lower();
        for n in allNotes {
            if n.title.lower() == wanted {
                target = n;
            }
        }
        if target is None {
            linkError = "No such note";
            return;
        }
        linkError = "";
        linkTitle = "";
        await link(noteId, target.id);
        await load();
    }

    async def getInsight {
        res: Insight | None = None;
        res = await note_insight(noteId);
        insight = res;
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
                {[
                    <li key={l.id}><Link to={"/notes/" + l.id}>{l.title}</Link></li>
                    for l in note.links_out
                ]}
            </ul>
            <h2>Linked from</h2>
            <ul>
                {[
                    <li key={l.id}><Link to={"/notes/" + l.id}>{l.title}</Link></li>
                    for l in note.backlinks
                ]}
            </ul>
            <p>{"Related: " + (", ".join(relatedTitles) if len(relatedTitles) > 0 else "none")}</p>
            <form onSubmit={addLink}>
                <input placeholder="Link to" value={linkTitle}
                    onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}/>
                <button type="submit">Add link</button>
            </form>
            {linkError and <p>{linkError}</p>}
            <button onClick={lambda { getInsight(); }}>Get insight</button>
            {insight and <div>
                <p>{insight.summary}</p>
                <p>{"Tags: " + ", ".join(insight.tags)}</p>
            </div>}
            <button onClick={lambda { doDelete(); }}>Delete note</button>
        </div>}
    </div>
}
