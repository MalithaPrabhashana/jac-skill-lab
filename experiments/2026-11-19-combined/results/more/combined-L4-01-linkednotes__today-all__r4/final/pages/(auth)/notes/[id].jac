import from "react" { useEffect }
import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteView, NoteSummary, get_note, link, delete_note, related, list_notes }
import from ai { Insight, note_insight }

def:pub NoteDetailPage -> JsxPage {
    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTitle: str = "",
        linkError: str = "",
        insightSummary: str = "",
        insightTags: str = "";

    params = useParams();
    noteId = params["id"];
    nav = useNavigate();

    async def refreshNote {
        noteResult: NoteView | None = None;
        noteResult = await get_note(noteId);
        note = noteResult;
        relatedResult: list[str] = [];
        relatedResult = await related(noteId, 2);
        relatedTitles = relatedResult;
    }

    async def handleAddLink -> None {
        target = linkTitle.strip();
        if not target {
            return;
        }
        allNotes: list[NoteSummary] = [];
        allNotes = await list_notes();
        matchId: str = "";
        for n in allNotes {
            if n.title.lower() == target.lower() {
                matchId = n.id;
            }
        }
        if not matchId {
            linkError = "No such note";
            return;
        }
        ok: bool = False;
        ok = await link(noteId, matchId);
        if not ok {
            linkError = "No such note";
            return;
        }
        linkError = "";
        linkTitle = "";
        await refreshNote();
    }

    async def handleGetInsight -> None {
        result: Insight | None = None;
        result = await note_insight(noteId);
        if result is None {
            return;
        }
        insightSummary = result.summary;
        insightTags = ", ".join(result.tags);
    }

    async def handleDelete {
        _ = await delete_note(noteId);
        nav("/notes");
    }

    useEffect(
        lambda {
            note = None;
            relatedTitles = [];
            insightSummary = "";
            insightTags = "";
            linkError = "";
            refreshNote();
            return;
        },
        [noteId]
    );

    if note is None {
        return <p>Loading...</p>;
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
            <input placeholder="Link to" value={linkTitle} onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }} />
            <button type="button" onClick={handleAddLink}>Add link</button>
        </form>
        {if linkError {
            <p>{linkError}</p>
        }}
        <button type="button" onClick={handleGetInsight}>Get insight</button>
        {if insightSummary {
            <div>
                <p>{insightSummary}</p>
                <p>Tags: {insightTags}</p>
            </div>
        }}
        <button type="button" onClick={handleDelete}>Delete note</button>
    </div>
}
