import from "@jac/runtime" { Link, useParams, useNavigate, jacLogout }
import from store { NoteSummary, NoteView, get_note, delete_note, link, related, list_notes }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTitle: str = "",
        linkError: str = "",
        insightSummary: str = "",
        insightTags: str = "";

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        if note is not None {
            relatedTitles = await related(noteId, 2);
        } else {
            relatedTitles = [];
        }
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        all_notes: list[NoteSummary] = [];
        all_notes = await list_notes();
        target_id: str | None = None;
        needle = linkTitle.strip().lower();
        for n in all_notes {
            if n.title.lower() == needle {
                target_id = n.id;
            }
        }
        if target_id is None {
            linkError = "No such note";
            return;
        }
        ok: bool = False;
        ok = await link(noteId, target_id);
        if not ok {
            linkError = "No such note";
            return;
        }
        linkError = "";
        linkTitle = "";
        await load();
    }

    async def getInsight {
        insight: Insight | None = None;
        insight = await note_insight(noteId);
        if insight is not None {
            insightSummary = insight.summary;
            insightTags = "Tags: " + ", ".join(insight.tags);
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
                {[<li key={n.id}><Link to={"/notes/" + n.id}>{n.title}</Link></li> for n in note.links_out]}
            </ul>
            <h2>Linked from</h2>
            <ul>
                {[<li key={n.id}><Link to={"/notes/" + n.id}>{n.title}</Link></li> for n in note.backlinks]}
            </ul>
            <p>{"Related: " + (", ".join(relatedTitles) if relatedTitles else "none")}</p>
            <form onSubmit={addLink}>
                <input placeholder="Link to" value={linkTitle}
                    onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}/>
                <button type="submit">Add link</button>
            </form>
            {linkError and <p>{linkError}</p>}
            <button onClick={lambda { getInsight(); }}>Get insight</button>
            {insightSummary and <p>{insightSummary}</p>}
            {insightTags and <p>{insightTags}</p>}
            <button onClick={lambda { doDelete(); }}>Delete note</button>
        </div>}
    </div>
}
