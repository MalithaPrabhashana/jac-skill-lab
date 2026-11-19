import from "@jac/runtime" { Link, useParams, useNavigate, jacLogout }
import from store { NoteView, NoteSummary, get_note, link, delete_note, related, list_notes }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        relatedText: str = "Related: none",
        linkTitle: str = "",
        error: str = "",
        insightSummary: str = "",
        insightTagsLine: str = "",
        showInsight: bool = False;

    params = useParams();
    noteId = params["id"];
    nav = useNavigate();

    can with entry { load(); }

    async def load {
        note = await get_note(noteId);
        rel: list[str] = [];
        rel = await related(noteId, 2);
        if len(rel) > 0 {
            relatedText = "Related: " + ", ".join(rel);
        } else {
            relatedText = "Related: none";
        }
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        allNotes: list[NoteSummary] = [];
        allNotes = await list_notes();
        target: NoteSummary | None = None;
        for n in allNotes {
            if n.title.lower() == linkTitle.strip().lower() {
                target = n;
            }
        }
        if target is None {
            error = "No such note";
            return;
        }
        error = "";
        await link(noteId, target.id);
        linkTitle = "";
        await load();
    }

    async def getInsight {
        ins: Insight | None = None;
        ins = await note_insight(noteId);
        if ins is not None {
            insightSummary = ins.summary;
            insightTagsLine = "Tags: " + ", ".join(ins.tags);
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
        {note is None and <p>Loading...</p>}
        {note is not None and <div>
            <button onClick={lambda { logOut(); }}>Log out</button>
            <Link to="/notes">All notes</Link>
            <h1>{note.title}</h1>
            <p>{note.body}</p>
            <h2>Links to</h2>
            <ul>
                {[<li key={s.id}><Link to={"/notes/" + s.id}>{s.title}</Link></li> for s in note.links_out]}
            </ul>
            <h2>Linked from</h2>
            <ul>
                {[<li key={s.id}><Link to={"/notes/" + s.id}>{s.title}</Link></li> for s in note.backlinks]}
            </ul>
            <p>{relatedText}</p>
            <form onSubmit={addLink}>
                <input placeholder="Link to" value={linkTitle}
                    onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}/>
                <button type="submit">Add link</button>
            </form>
            {error and <p>{error}</p>}
            <button onClick={lambda { getInsight(); }}>Get insight</button>
            {showInsight and <div>
                <p>{insightSummary}</p>
                <p>{insightTagsLine}</p>
            </div>}
            <button onClick={lambda { doDelete(); }}>Delete note</button>
        </div>}
    </div>
}
