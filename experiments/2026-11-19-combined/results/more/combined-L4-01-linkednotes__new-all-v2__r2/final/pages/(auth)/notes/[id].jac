import from "@jac/runtime" { Link, useParams, useNavigate, jacLogout }
import from store { NoteView, NoteSummary, get_note, delete_note, link, related, list_notes }
import from ai { Insight, note_insight }

def:pub NoteDetailPage -> JsxPage {
    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTitle: str = "",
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
        linkError = "";
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        all: list[NoteSummary] = [];
        all = await list_notes();
        target: NoteSummary | None = None;
        for n in all {
            if n.title.lower() == linkTitle.strip().lower() {
                target = n;
            }
        }
        if target is None {
            linkError = "No such note";
            return;
        }
        ok: bool = False;
        ok = await link(noteId, target.id);
        linkError = "";
        linkTitle = "";
        await load();
    }

    async def getInsight {
        insight = await note_insight(noteId);
    }

    async def doDelete {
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
                {[
                    <li key={t.id}><Link to={"/notes/" + t.id}>{t.title}</Link></li>
                    for t in note.links_out
                ]}
            </ul>
            <h3>Linked from</h3>
            <ul>
                {[
                    <li key={f.id}><Link to={"/notes/" + f.id}>{f.title}</Link></li>
                    for f in note.backlinks
                ]}
            </ul>
            <p>Related: {", ".join(relatedTitles) if relatedTitles else "none"}</p>
            <form onSubmit={addLink}>
                <input placeholder="Link to" value={linkTitle}
                    onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}/>
                <button type="submit">Add link</button>
            </form>
            {linkError and <p>{linkError}</p>}
            <button onClick={lambda { getInsight(); }}>Get insight</button>
            {insight and <div>
                <p>{insight.summary}</p>
                <p>Tags: {", ".join(insight.tags)}</p>
            </div>}
            <button onClick={lambda { doDelete(); }}>Delete note</button>
        </div>}
    </div>
}
