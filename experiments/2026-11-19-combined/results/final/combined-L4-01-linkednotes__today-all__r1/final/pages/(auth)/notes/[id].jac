import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteView, NoteSummary, get_note, delete_note, link, related, list_notes }
import from ai { Insight, note_insight }

def:pub NoteDetail() -> JsxPage {
    params = useParams();
    noteId = params["id"];
    nav = useNavigate();

    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTitle: str = "",
        linkError: str = "",
        insight: Insight | None = None,
        notFound: bool = False;

    can with entry {
        loadNote();
    }

    async def loadNote() -> None {
        if not noteId {
            return;
        }
        result: NoteView | None = None;
        result = await get_note(noteId);
        if result is None {
            notFound = True;
            return;
        }
        notFound = False;
        note = result;
        relatedTitles = await related(noteId, 2);
    }

    async def handleAddLink() -> None {
        if not noteId {
            return;
        }
        allNotes: list[NoteSummary] = [];
        allNotes = await list_notes();
        target: NoteSummary | None = None;
        for n in allNotes {
            if n.title.lower() == linkTitle.lower() {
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
        await loadNote();
    }

    async def handleGetInsight() -> None {
        if not noteId {
            return;
        }
        insight = await note_insight(noteId);
    }

    async def handleDelete() -> None {
        if not noteId {
            return;
        }
        await delete_note(noteId);
        nav("/notes");
    }

    if notFound {
        return <div><Link to="/notes">All notes</Link></div>;
    }
    if note is None {
        return <div><Link to="/notes">All notes</Link></div>;
    }

    relatedText = "none";
    if len(relatedTitles) > 0 {
        relatedText = ", ".join(relatedTitles);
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
        <p>Related: {relatedText}</p>
        <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); handleAddLink(); }}>
            <input
                placeholder="Link to"
                value={linkTitle}
                onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}
            />
            <button type="submit">Add link</button>
        </form>
        {if linkError { <p>{linkError}</p> }}
        <button onClick={handleGetInsight}>Get insight</button>
        {if insight is not None {
            <div>
                <p>{insight.summary}</p>
                <p>Tags: {", ".join(insight.tags)}</p>
            </div>
        }}
        <button onClick={handleDelete}>Delete note</button>
    </div>
}
