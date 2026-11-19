import from store { NoteView, NoteSummary, get_note, delete_note, link, related, list_notes }
import from ai { Insight, note_insight }
import from "@jac/runtime" { Link, useParams, useNavigate }

def:pub NotePage -> JsxPage {
    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTitle: str = "",
        linkError: str = "",
        insightSummary: str = "",
        insightTags: str = "";

    can with entry {
        load();
    }

    async def load {
        note = await get_note(noteId);
        if note is not None {
            relatedTitles = await related(noteId, 2);
        }
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        if note is None {
            return;
        }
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
        ok = await link(note.id, target.id);
        if not ok {
            linkError = "No such note";
            return;
        }
        linkError = "";
        linkTitle = "";
        await load();
    }

    async def doDelete {
        await delete_note(noteId);
        nav("/notes");
    }

    async def getInsight {
        result: Insight | None = None;
        result = await note_insight(noteId);
        if result is not None {
            insightSummary = result.summary;
            insightTags = ", ".join(result.tags);
        }
    }

    <div>
        <Link to="/notes">All notes</Link>
        {note is not None and <div>
            <h1>{note.title}</h1>
            <p>{note.body}</p>
            <h2>Links to</h2>
            <ul>
                {[
                    <li key={n.id}><Link to={"/notes/" + n.id}>{n.title}</Link></li>
                    for n in note.links_out
                ]}
            </ul>
            <h2>Linked from</h2>
            <ul>
                {[
                    <li key={n.id}><Link to={"/notes/" + n.id}>{n.title}</Link></li>
                    for n in note.backlinks
                ]}
            </ul>
            <p>Related: {", ".join(relatedTitles) if len(relatedTitles) > 0 else "none"}</p>
            <form onSubmit={addLink}>
                <input placeholder="Link to" value={linkTitle}
                    onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}/>
                <button type="submit">Add link</button>
            </form>
            {linkError and <p>{linkError}</p>}
            <button onClick={lambda { getInsight(); }}>Get insight</button>
            {insightSummary and <div>
                <p>{insightSummary}</p>
                <p>Tags: {insightTags}</p>
            </div>}
            <button onClick={lambda { doDelete(); }}>Delete note</button>
        </div>}
    </div>
}
