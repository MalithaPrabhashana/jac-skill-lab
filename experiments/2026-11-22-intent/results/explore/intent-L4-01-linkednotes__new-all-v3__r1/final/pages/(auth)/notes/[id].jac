import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Note, RelatedNote, list_notes, update_note, delete_note, link_notes, unlink_notes, direct_links, related_notes }
import from ai { summarize_note }

def:pub NotePage -> JsxPage {
    has note: Note | None = None,
        allNotes: list[Note] = [],
        linked: list[Note] = [],
        related: list[RelatedNote] = [],
        title: str = "",
        content: str = "",
        editing: bool = False,
        linkTarget: str = "",
        summary: str = "",
        summarizing: bool = False,
        error: str = "";

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        allN: list[Note] = [];
        allN = await list_notes();
        found: Note | None = None;
        for n in allN {
            if jid(n) == noteId {
                found = n;
            }
        }
        note = found;
        allNotes = allN;
        if note is not None {
            title = note.title;
            content = note.content;
        }
        linked = await direct_links(noteId);
        related = await related_notes(noteId);
        summary = "";
        editing = False;
    }

    async def save {
        ok: bool = False;
        ok = await update_note(noteId, title, content);
        if ok {
            error = "";
            await load();
        } else {
            error = "Could not save.";
        }
    }

    async def cancelEdit {
        editing = False;
        if note is not None {
            title = note.title;
            content = note.content;
        }
    }

    async def remove {
        await delete_note(noteId);
        nav("/");
    }

    async def addLink {
        if not linkTarget {
            return;
        }
        await link_notes(noteId, linkTarget);
        linkTarget = "";
        await load();
    }

    async def removeLink(otherId: str) {
        await unlink_notes(noteId, otherId);
        await load();
    }

    async def summarize {
        summarizing = True;
        res: str = "";
        res = await summarize_note(noteId);
        summary = res;
        summarizing = False;
    }

    linkedIds: list[str] = [jid(n) for n in linked];
    candidates: list[Note] = [n for n in allNotes if jid(n) != noteId and jid(n) not in linkedIds];

    <div>
        <Link to="/">Back to notes</Link>
        {note is None and <p>Note not found.</p>}
        {note is not None and <div>
            {editing and <div>
                <input value={title} onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <br/>
                <textarea value={content} onChange={lambda (e: ChangeEvent) { content = e.target.value; }}/>
                <br/>
                <button onClick={lambda { save(); }}>Save</button>
                <button onClick={lambda { cancelEdit(); }}>Cancel</button>
            </div>}
            {not editing and <div>
                <h2>{note.title}</h2>
                <p>{note.content}</p>
                <button onClick={lambda { editing = True; }}>Edit</button>
                <button onClick={lambda { remove(); }}>Delete</button>
            </div>}
            {error and <p>{error}</p>}

            <section>
                <h3>Summarize with AI</h3>
                <button onClick={lambda { summarize(); }} disabled={summarizing}>
                    {"Summarizing..." if summarizing else "Summarize this note"}
                </button>
                {summary and <p>{summary}</p>}
            </section>

            <section>
                <h3>Linked notes</h3>
                <ul>
                    {[
                        <li key={jid(n)}>
                            <Link to={"/notes/" + jid(n)}>{n.title}</Link>
                            {" "}
                            <button onClick={lambda { removeLink(jid(n)); }}>Unlink</button>
                        </li>
                        for n in linked
                    ]}
                </ul>
                {len(linked) == 0 and <p>Not linked to any notes yet.</p>}
                {len(candidates) > 0 and <div>
                    <select value={linkTarget} onChange={lambda (e: ChangeEvent) { linkTarget = e.target.value; }}>
                        <option value="">Link to a note...</option>
                        {[<option key={jid(n)} value={jid(n)}>{n.title}</option> for n in candidates]}
                    </select>
                    <button onClick={lambda { addLink(); }}>Link</button>
                </div>}
            </section>

            <section>
                <h3>Related notes</h3>
                <p>Includes notes connected directly and through other notes.</p>
                <ul>
                    {[
                        <li key={r.id}>
                            <Link to={"/notes/" + r.id}>{r.title}</Link>
                            {" "}
                            <span>{"(direct)" if r.depth == 1 else "(connected via other notes)"}</span>
                        </li>
                        for r in related
                    ]}
                </ul>
                {len(related) == 0 and <p>No related notes yet. Link this note to others to see connections here.</p>}
            </section>
        </div>}
    </div>
}
