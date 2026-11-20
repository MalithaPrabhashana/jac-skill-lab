import from "@jac/runtime" { Link, useParams, useNavigate, jacLogout }
import from store { NoteView, NoteSummary, get_note, delete_note, link, list_notes, related }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        linkTitle: str = "",
        linkError: str = "",
        relatedText: str = "",
        insightSummary: str = "",
        insightTags: str = "";

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        await loadRelated();
    }

    async def loadRelated {
        titles: list[str] = [];
        titles = await related(noteId, 2);
        relatedText = ", ".join(titles) if titles else "none";
    }

    async def addLink(e: FormEvent) {
        e.preventDefault();
        all_notes: list[NoteSummary] = [];
        all_notes = await list_notes();
        target: NoteSummary | None = None;
        for s in all_notes {
            if s.title.lower() == linkTitle.strip().lower() {
                target = s;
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
        res: Insight | None = None;
        res = await note_insight(noteId);
        if res is None {
            return;
        }
        insightSummary = res.summary;
        insightTags = "Tags: " + ", ".join(res.tags);
    }

    async def deleteNote {
        await delete_note(noteId);
        nav("/notes");
    }

    noteTitle: str = note.title if note else "";
    noteBody: str = note.body if note else "";
    linksOut: list[NoteSummary] = note.links_out if note else [];
    backlinks: list[NoteSummary] = note.backlinks if note else [];

    <div>
        <button onClick={lambda { jacLogout(); nav("/login"); }}>Log out</button>
        <Link to="/notes">All notes</Link>
        <h1>{noteTitle}</h1>
        <p>{noteBody}</p>
        <h3>Links to</h3>
        <ul>
            {[
                <li key={s.id}><Link to={f"/notes/{s.id}"}>{s.title}</Link></li>
                for s in linksOut
            ]}
        </ul>
        <h3>Linked from</h3>
        <ul>
            {[
                <li key={s.id}><Link to={f"/notes/{s.id}"}>{s.title}</Link></li>
                for s in backlinks
            ]}
        </ul>
        <p>Related: {relatedText}</p>
        <form onSubmit={addLink}>
            <input placeholder="Link to" value={linkTitle}
                onChange={lambda (e: ChangeEvent) { linkTitle = e.target.value; }}/>
            <button type="submit">Add link</button>
        </form>
        {linkError and <p>{linkError}</p>}
        <button onClick={lambda { getInsight(); }}>Get insight</button>
        {insightSummary and <p>{insightSummary}</p>}
        {insightTags and <p>{insightTags}</p>}
        <button onClick={lambda { deleteNote(); }}>Delete note</button>
    </div>
}
