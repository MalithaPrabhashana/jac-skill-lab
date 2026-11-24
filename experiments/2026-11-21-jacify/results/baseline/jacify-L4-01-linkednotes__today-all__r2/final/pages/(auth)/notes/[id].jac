"""A single note: its body, its links, related notes, insight, and delete."""

import from "@jac/runtime" { Link, useNavigate, useParams }
import from store { NoteSummary, NoteView, get_note, related, list_notes, link, delete_note }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    params = useParams();
    id = params["id"];

    has note: NoteView | None = None,
        rel: list[str] = [],
        target: str = "",
        error: str = "",
        insight: Insight | None = None;

    nav = useNavigate();

    can with id entry {
        load();
    }

    async def load -> None;
    async def onLink(e: FormEvent) -> None;
    async def onGetInsight -> None;
    async def onDelete -> None;

    if note is None {
        return <p>Loading...</p>;
    }

    relText = "none";
    if len(rel) > 0 {
        relText = ", ".join(rel);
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
        <p>Related: {relText}</p>
        <form onSubmit={onLink}>
            <input
                placeholder="Link to"
                value={target}
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }}
            />
            <button type="submit">Add link</button>
        </form>
        {if error { <p>{error}</p> }}
        <button onClick={onGetInsight}>Get insight</button>
        {if insight is not None {
            <div>
                <p>{insight.summary}</p>
                <p>Tags: {", ".join(insight.tags)}</p>
            </div>
        }}
        <button onClick={onDelete}>Delete note</button>
    </div>
}
