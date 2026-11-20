import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { get_note, list_notes, link, delete_note, related, NoteView, NoteSummary }
import from ai { note_insight, Insight }

def:pub NoteDetailPage -> JsxPage {
    has note: NoteView | None = None,
        relatedTitles: list[str] = [],
        linkTitle: str = "",
        linkError: str = "",
        insightSummary: str = "",
        insightTags: str = "",
        loadedId: str = "";

    params = useParams();
    rawId = params["id"];
    nav = useNavigate();

    can with entry {
        if rawId and loadedId != rawId {
            loadedId = rawId;
            loadNote();
        }
    }

    async def loadNote {
        freshNote: NoteView | None = None;
        freshNote = await get_note(rawId);
        note = freshNote;
        if freshNote is not None {
            freshRelated: list[str] = [];
            freshRelated = await related(rawId, 2);
            relatedTitles = freshRelated;
        } else {
            relatedTitles = [];
        }
    }

    async def handleAddLink -> None {
        wanted = linkTitle.strip().lower();
        if wanted == "" {
            return;
        }
        notesList: list[NoteSummary] = [];
        notesList = await list_notes();
        target: NoteSummary | None = None;
        for ns in notesList {
            if ns.title.lower() == wanted {
                target = ns;
            }
        }
        if target is None {
            linkError = "No such note";
            return;
        }
        ok: bool = False;
        ok = await link(rawId, target.id);
        if ok {
            linkError = "";
            linkTitle = "";
            await loadNote();
        } else {
            linkError = "No such note";
        }
    }

    async def handleInsight {
        result: Insight | None = None;
        result = await note_insight(rawId);
        if result is not None {
            insightSummary = result.summary;
            insightTags = ", ".join(result.tags);
        }
    }

    async def handleDelete {
        await delete_note(rawId);
        nav("/notes");
    }

    if not rawId {
        return <p>Not found</p>;
    }

    if note is None {
        return <p>Loading...</p>;
    }

    relatedText = ", ".join(relatedTitles) if len(relatedTitles) > 0 else "none";

    <div className="note-detail-page">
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

        <form>
            <input
                type="text"
                placeholder="Link to"
                value={linkTitle}
                onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}
            />
            <button type="button" onClick={handleAddLink}>Add link</button>
            {if linkError { <p>{linkError}</p> }}
        </form>

        <button type="button" onClick={handleInsight}>Get insight</button>
        {if insightSummary {
            <div>
                <p>{insightSummary}</p>
                <p>Tags: {insightTags}</p>
            </div>
        }}

        <button type="button" onClick={handleDelete}>Delete note</button>
    </div>
}
