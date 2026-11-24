import from "@jac/runtime" { Link, useParams, useNavigate, jacLogout }
import from store { NoteView, NoteSummary, get_note, delete_note, link, related, list_notes }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        related_titles: list[str] = [],
        linkTitle: str = "",
        linkError: str = "",
        insight: Insight | None = None;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry {
        load();
    }

    async def load {
        insight = None;
        linkError = "";
        note = await get_note(noteId);
        if note is not None {
            related_titles = await related(noteId, 2);
        }
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        if note is None {
            return;
        }
        all_notes: list[NoteSummary] = [];
        all_notes = await list_notes();
        target_id: str = "";
        found = False;
        for n in all_notes {
            if n.title.lower() == linkTitle.strip().lower() {
                target_id = n.id;
                found = True;
            }
        }
        if not found {
            linkError = "No such note";
            return;
        }
        await link(note.id, target_id);
        linkError = "";
        linkTitle = "";
        await load();
    }

    async def getInsight {
        if note is None {
            return;
        }
        insight = await note_insight(note.id);
    }

    async def removeNote {
        if note is None {
            return;
        }
        await delete_note(note.id);
        nav("/notes");
    }

    <div>
        <button onClick={lambda { jacLogout(); nav("/login"); }}>Log out</button>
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
            <p>Related: {", ".join(related_titles) if related_titles else "none"}</p>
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
            <button onClick={lambda { removeNote(); }}>Delete note</button>
        </div>}
    </div>
}
