import from "@jac/runtime" { Link, useParams, useNavigate, jacLogout }
import from store { NoteView, NoteSummary, get_note, delete_note, link as link_notes, list_notes, related }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        linkTitle: str = "",
        linkError: str = "",
        relatedTitles: list[str] = [],
        insight: Insight | None = None;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    def doLogout {
        jacLogout();
        nav("/login");
    }

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        relatedTitles = await related(noteId, 2);
        insight = None;
        linkError = "";
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        target = linkTitle.strip();
        if not target {
            return;
        }
        all_notes: list[NoteSummary] = [];
        all_notes = await list_notes();
        match_id: str | None = None;
        for n in all_notes {
            if n.title.lower() == target.lower() {
                match_id = n.id;
            }
        }
        if match_id is None {
            linkError = "No such note";
            return;
        }
        ok: bool = False;
        ok = await link_notes(noteId, match_id);
        if not ok {
            linkError = "No such note";
            return;
        }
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
        <button onClick={lambda { doLogout(); }}>Log out</button>
        <Link to="/notes">All notes</Link>
        {note and
            <div>
                <h2>{note.title}</h2>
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
                        <li key={b.id}><Link to={"/notes/" + b.id}>{b.title}</Link></li>
                        for b in note.backlinks
                    ]}
                </ul>
                <p>Related: {", ".join(relatedTitles) if relatedTitles else "none"}</p>
            </div>
        }
        <form onSubmit={addLink}>
            <input placeholder="Link to" value={linkTitle}
                onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}/>
            <button type="submit">Add link</button>
        </form>
        {linkError and <p>{linkError}</p>}
        <button onClick={lambda { getInsight(); }}>Get insight</button>
        {insight and <p>{insight.summary}</p>}
        {insight and <p>Tags: {", ".join(insight.tags)}</p>}
        <button onClick={lambda { doDelete(); }}>Delete note</button>
    </div>
}
