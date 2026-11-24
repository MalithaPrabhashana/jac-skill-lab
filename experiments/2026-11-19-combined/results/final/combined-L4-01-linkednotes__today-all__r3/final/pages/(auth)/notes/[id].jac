import from "@jac/runtime" { Link, useParams, useNavigate }
import from ..logout_button { LogoutButton }
import from store { NoteView, NoteSummary, get_note, delete_note, link, list_notes, related }
import from ai { Insight, note_insight }

def:pub NoteDetailPage -> JsxPage {
    params = useParams();
    note_id = params["id"];
    nav = useNavigate();

    has note: NoteView | None = None;
    has related_titles: list[str] = [];
    has link_to: str = "";
    has link_error: bool = False;
    has insight: Insight | None = None;

    async def refresh {
        fetched: NoteView | None = None;
        titles: list[str] = [];
        fetched = await get_note(note_id);
        note = fetched;
        titles = await related(note_id, 2);
        related_titles = titles;
    }

    can with entry {
        refresh();
    }

    async def handle_add_link(e: FormEvent) {
        e.preventDefault();
        all_notes: list[NoteSummary] = [];
        target: NoteSummary | None = None;
        all_notes = await list_notes();
        wanted = link_to.strip().lower();
        for n in all_notes {
            if n.title.lower() == wanted {
                target = n;
                break;
            }
        }
        if target is None {
            link_error = True;
            return;
        }
        ok: bool = False;
        ok = await link(note_id, target.id);
        if not ok {
            link_error = True;
            return;
        }
        link_error = False;
        link_to = "";
        await refresh();
    }

    async def handle_get_insight {
        result: Insight | None = None;
        result = await note_insight(note_id);
        insight = result;
    }

    async def handle_delete {
        await delete_note(note_id);
        nav("/notes");
    }

    has_note: bool = note is not None;
    note_title: str = note.title if note else "";
    note_body: str = note.body if note else "";
    links_out: list[NoteSummary] = note.links_out if note else [];
    backlinks: list[NoteSummary] = note.backlinks if note else [];
    has_insight: bool = insight is not None;
    insight_summary: str = insight.summary if insight else "";
    insight_tags_text: str = ", ".join(insight.tags) if insight else "";

    <div>
        <LogoutButton />
        <Link to="/notes">All notes</Link>
        {has_note and <h1>{note_title}</h1>}
        {has_note and <p>{note_body}</p>}
        {has_note and <h2>Links to</h2>}
        {has_note and <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in links_out
            ]}
        </ul>}
        {has_note and <h2>Linked from</h2>}
        {has_note and <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in backlinks
            ]}
        </ul>}
        <p>Related: {", ".join(related_titles) if related_titles else "none"}</p>
        <form onSubmit={handle_add_link}>
            <input
                type="text"
                placeholder="Link to"
                value={link_to}
                onChange={lambda (e: ChangeEvent) { link_to = e.target.value; }}
            />
            <button type="submit">Add link</button>
        </form>
        {link_error and <p>No such note</p>}
        <button onClick={handle_get_insight}>Get insight</button>
        {has_insight and <div>
            <p>{insight_summary}</p>
            <p>Tags: {insight_tags_text}</p>
        </div>}
        <button onClick={handle_delete}>Delete note</button>
    </div>
}
