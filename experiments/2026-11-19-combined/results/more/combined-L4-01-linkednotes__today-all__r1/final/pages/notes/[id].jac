"""Linked notes - a single note page."""

import from "@jac/runtime" { Link, Navigate, useNavigate, useParams, jacIsLoggedIn, jacLogout }
import from store { NoteSummary, NoteView, get_note, list_notes, delete_note, link, related }
import from ai { Insight, note_insight }

def:pub NoteDetailPage -> JsxPage {
    has note: NoteView | None = None,
        allNotes: list[NoteSummary] = [],
        relatedTitles: list[str] = [],
        linkTarget: str = "",
        linkError: str = "",
        insight: Insight | None = None;

    nav = useNavigate();
    params = useParams();
    noteId = params["id"];

    async def loadAll {
        if not noteId {
            return;
        }
        note = await get_note(noteId);
        relatedTitles = await related(noteId, 2);
        allNotes = await list_notes();
    }

    can with [noteId] entry {
        if jacIsLoggedIn() {
            loadAll();
        }
    }

    async def handleAddLink(e: FormEvent) {
        e.preventDefault();
        target = linkTarget.strip().lower();
        found: NoteSummary | None = None;
        for n in allNotes {
            if n.title.lower() == target {
                found = n;
            }
        }
        if found is None {
            linkError = "No such note";
            return;
        }
        ok: bool = False;
        ok = await link(noteId, found.id);
        if ok {
            linkError = "";
            linkTarget = "";
            await loadAll();
        } else {
            linkError = "No such note";
        }
    }

    async def handleInsight {
        insight = await note_insight(noteId);
    }

    async def handleDelete {
        await delete_note(noteId);
        nav("/notes");
    }

    def handleLogout {
        jacLogout();
        nav("/login");
    }

    if not jacIsLoggedIn() {
        return <Navigate to="/login" replace={True} />;
    }

    if note is None {
        return <div><Link to="/notes">All notes</Link></div>;
    }

    <div style={{"maxWidth": "600px", "margin": "2rem auto", "fontFamily": "system-ui"}}>
        <button onClick={handleLogout}>Log out</button>
        <div><Link to="/notes">All notes</Link></div>
        <h1>{note.title}</h1>
        <p>{note.body}</p>

        <h3>Links to</h3>
        <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in note.links_out
            ]}
        </ul>

        <h3>Linked from</h3>
        <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in note.backlinks
            ]}
        </ul>

        <p>Related: {", ".join(relatedTitles) if len(relatedTitles) > 0 else "none"}</p>

        <form onSubmit={handleAddLink}>
            <input
                placeholder="Link to"
                value={linkTarget}
                onChange={lambda (e: ChangeEvent) { linkTarget = e.target.value; }}
            />
            <button type="submit">Add link</button>
        </form>
        {linkError and <p style={{"color": "red"}}>{linkError}</p>}

        <div style={{"marginTop": "1rem"}}>
            <button onClick={handleInsight}>Get insight</button>
            {insight and <p>{insight.summary}</p>}
            {insight and <p>Tags: {", ".join(insight.tags)}</p>}
        </div>

        <div style={{"marginTop": "1rem"}}>
            <button onClick={handleDelete}>Delete note</button>
        </div>
    </div>
}
