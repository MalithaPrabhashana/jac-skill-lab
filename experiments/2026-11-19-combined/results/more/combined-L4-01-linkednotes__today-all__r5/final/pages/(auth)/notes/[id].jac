"""Single note page: view, link, get insight, delete."""

import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteView, NoteSummary, get_note, link, delete_note, related, list_notes }
import from ai { Insight, note_insight }

def:pub NoteDetailPage -> JsxPage {
    params = useParams();
    note_id = params["id"];
    nav = useNavigate();

    has note: NoteView | None = None;
    has related_titles: list[str] = [];
    has link_title: str = "";
    has link_error: str = "";
    has insight_summary: str = "";
    has insight_tags: str = "";
    has loaded_id: str = "";

    async def load_note {
        fetched: NoteView | None = None;
        fetched = await get_note(note_id);
        note = fetched;
        rel: list[str] = [];
        rel = await related(note_id, 2);
        related_titles = rel;
    }

    can with entry {
        if loaded_id != note_id {
            loaded_id = note_id;
            load_note();
        }
    }

    async def handle_add_link(e: FormEvent) {
        e.preventDefault();
        all_notes: list[NoteSummary] = [];
        all_notes = await list_notes();
        target_id: str = "";
        found: bool = False;
        for n in all_notes {
            if n.title.lower() == link_title.lower() {
                target_id = n.id;
                found = True;
            }
        }
        if not found {
            link_error = "No such note";
            return;
        }
        link_error = "";
        link_title = "";
        ok: bool = False;
        ok = await link(note_id, target_id);
        if ok {
            await load_note();
        }
    }

    async def handle_delete {
        await delete_note(note_id);
        nav("/notes");
    }

    async def handle_get_insight {
        result: Insight | None = None;
        result = await note_insight(note_id);
        if result is not None {
            insight_summary = result.summary;
            insight_tags = ", ".join(result.tags);
        }
    }

    if note is None {
        return <p>Loading...</p>;
    }

    related_text = ", ".join(related_titles) if len(related_titles) > 0 else "none";

    <div>
        <Link to="/notes">All notes</Link>
        <h1>{note.title}</h1>
        <p>{note.body}</p>
        <h2>Links to</h2>
        <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in note.links_out
            ]}
        </ul>
        <h2>Linked from</h2>
        <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in note.backlinks
            ]}
        </ul>
        <p>Related: {related_text}</p>
        <form onSubmit={handle_add_link}>
            <input
                placeholder="Link to"
                value={link_title}
                onChange={lambda (e: ChangeEvent) { link_title = e.target.value; }}
            />
            <button type="submit">Add link</button>
        </form>
        {<p>{link_error}</p> if link_error else None}
        <button onClick={handle_get_insight}>Get insight</button>
        {<p>{insight_summary}</p> if insight_summary else None}
        {<p>Tags: {insight_tags}</p> if insight_tags else None}
        <button onClick={handle_delete}>Delete note</button>
    </div>
}
