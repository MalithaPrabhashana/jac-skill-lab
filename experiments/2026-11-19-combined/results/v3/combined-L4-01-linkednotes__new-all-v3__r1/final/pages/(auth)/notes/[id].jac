import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteView, NoteSummary, get_note, link, delete_note, list_notes, related }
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
        rel: list[str] = [];
        rel = await related(noteId, 2);
        relatedTitles = rel;
        insightSummary = "";
        insightTags = "";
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
        if not ok {
            linkError = "No such note";
            return;
        }
        linkError = "";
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

    async def deleteThis {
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
            <button onClick={lambda { deleteThis(); }}>Delete note</button>
        </div>}
    </div>
}
