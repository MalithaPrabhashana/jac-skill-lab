import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteView, NoteSummary, get_note, delete_note, link, related, list_notes }
import from ai { Insight, note_insight }

def:pub NoteDetailPage() -> JsxPage {
    has note: NoteView | None = None;
    has relatedTitles: list[str] = [];
    has linkTitle: str = "";
    has linkError: str = "";
    has insight: Insight | None = None;

    params = useParams();
    nav = useNavigate();
    noteIdRaw = params["id"];
    noteId: str = (noteIdRaw as str) if noteIdRaw else "";

    can with entry { loadNote(); }

    async def loadNote() {
        if noteId == "" {
            return;
        }
        note = await get_note(noteId);
        relatedTitles = await related(noteId, 2);
    }

    def handle_link_change(e: ChangeEvent) {
        linkTitle = e.target.value;
    }

    async def handle_add_link_submit(e: any) {
        e.preventDefault();
        if noteId == "" {
            return;
        }
        allNotes = await list_notes();
        target: NoteSummary | None = None;
        for n in allNotes {
            if n.title.lower() == linkTitle.strip().lower() {
                target = n;
            }
        }
        if target is None {
            linkError = "No such note";
            return;
        }
        ok = await link(noteId, target.id);
        if ok {
            linkError = "";
            linkTitle = "";
            note = await get_note(noteId);
            relatedTitles = await related(noteId, 2);
        } else {
            linkError = "No such note";
        }
    }

    async def handle_get_insight() {
        if noteId == "" {
            return;
        }
        insight = await note_insight(noteId);
    }

    async def handle_delete() {
        if noteId == "" {
            return;
        }
        await delete_note(noteId);
        nav("/notes");
    }

    if note is None {
        return <div><Link to="/notes">All notes</Link></div>;
    }

    relatedText = "none" if len(relatedTitles) == 0 else ", ".join(relatedTitles);

    <div>
        <Link to="/notes">All notes</Link>
        <h1>{note.title}</h1>
        <p>{note.body}</p>
        <h2>Links to</h2>
        <ul>
            {for n in note.links_out { <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li> }}
        </ul>
        <h2>Linked from</h2>
        <ul>
            {for n in note.backlinks { <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li> }}
        </ul>
        <p>Related: {relatedText}</p>
        <form onSubmit={handle_add_link_submit}>
            <input placeholder="Link to" value={linkTitle} onChange={handle_link_change} />
            <button type="submit">Add link</button>
        </form>
        {if linkError != "" { <p>{linkError}</p> }}
        <button onClick={handle_get_insight}>Get insight</button>
        {if insight is not None {
            <div>
                <p>{insight.summary}</p>
                <p>Tags: {", ".join(insight.tags)}</p>
            </div>
        }}
        <button onClick={handle_delete}>Delete note</button>
    </div>
}
