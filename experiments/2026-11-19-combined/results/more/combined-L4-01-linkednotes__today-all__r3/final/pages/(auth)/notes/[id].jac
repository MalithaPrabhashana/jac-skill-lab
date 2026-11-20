import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteView, NoteSummary, get_note, link, delete_note, related, list_notes }
import from ai { Insight, note_insight }

def:pub NoteDetailPage() -> JsxPage {
    params = useParams();
    noteId = params["id"];
    nav = useNavigate();

    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTitle: str = "",
        linkError: str = "",
        insightSummary: str = "",
        insightTags: list[str] = [];

    can with entry { loadNote(); }

    async def loadNote -> None {
        fetched: NoteView | None = None;
        rel: list[str] = [];
        fetched = await get_note(noteId);
        note = fetched;
        rel = await related(noteId, 2);
        relatedTitles = rel;
    }

    async def handleAddLink -> None {
        target = linkTitle.strip();
        if target == "" {
            return;
        }
        notesList: list[NoteSummary] = [];
        notesList = await list_notes();
        targetId: str = "";
        found: bool = False;
        for n in notesList {
            if n.title.lower() == target.lower() {
                targetId = n.id;
                found = True;
            }
        }
        if not found {
            linkError = "No such note";
            return;
        }
        ok: bool = False;
        ok = await link(noteId, targetId);
        if not ok {
            linkError = "No such note";
            return;
        }
        linkError = "";
        linkTitle = "";
        await loadNote();
    }

    async def handleInsight -> None {
        insight: Insight | None = None;
        insight = await note_insight(noteId);
        if insight is not None {
            insightSummary = insight.summary;
            insightTags = insight.tags;
        }
    }

    async def handleDelete -> None {
        await delete_note(noteId);
        nav("/notes");
    }

    if not noteId or note is None {
        return <p>Not found</p>;
    }

    <div>
        <Link to="/notes">All notes</Link>
        <h1>{note.title}</h1>
        <p>{note.body}</p>
        <h2>Links to</h2>
        <ul>
            {for n in note.links_out {
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
            }}
        </ul>
        <h2>Linked from</h2>
        <ul>
            {for n in note.backlinks {
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
            }}
        </ul>
        <p>Related: {", ".join(relatedTitles) if len(relatedTitles) > 0 else "none"}</p>
        <form>
            <input
                placeholder="Link to"
                value={linkTitle}
                onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}
            />
            <button type="button" onClick={handleAddLink}>Add link</button>
        </form>
        {if linkError { <p>{linkError}</p> }}
        <button type="button" onClick={handleInsight}>Get insight</button>
        {if insightSummary { <p>{insightSummary}</p> }}
        {if len(insightTags) > 0 { <p>Tags: {", ".join(insightTags)}</p> }}
        <button type="button" onClick={handleDelete}>Delete note</button>
    </div>
}
