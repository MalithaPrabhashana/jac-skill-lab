import from "@jac/runtime" { Outlet }
import from store { Note, add_note, list_notes, update_note, toggle_favorite, delete_note }

def:pub NotesPage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        text: str = "",
        editingId: str | None = None,
        editTitle: str = "",
        editText: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        notes = await list_notes();
    }

    async def addNote(e: FormEvent) {
        e.preventDefault();
        made: Note | None = None;
        made = await add_note(title, text);
        if made is None {
            error = "Title and text are required";
            return;
        }
        error = "";
        title = "";
        text = "";
        await load();
    }

    async def deleteNote(id: str) {
        ok: bool = False;
        ok = await delete_note(id);
        if ok {
            await load();
        }
    }

    async def toggleFav(id: str) {
        ok: bool = False;
        ok = await toggle_favorite(id);
        if ok {
            await load();
        }
    }

    async def startEdit(note: Note) {
        editingId = jid(note);
        editTitle = note.title;
        editText = note.text;
    }

    async def saveEdit {
        ok: bool = False;
        if editingId is not None {
            ok = await update_note(editingId, editTitle, editText);
            if ok {
                editingId = None;
                await load();
            }
        }
    }

    async def cancelEdit {
        editingId = None;
        editTitle = "";
        editText = "";
    }

    <div>
        <h1>My Notes</h1>

        <div>
            <h2>Add a new note</h2>
            <form onSubmit={addNote}>
                <input placeholder="Note title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}/>
                <textarea placeholder="Note text" value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}/>
                {error and <p>{error}</p>}
                <button type="submit">Add Note</button>
            </form>
        </div>

        <div>
            {<p>No notes yet. Create one to get started!</p> if len(notes) == 0 else
                <div>
                    {[
                        <div key={jid(n)}>
                            {<div>
                                <input value={editTitle}
                                    onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}/>
                                <textarea value={editText}
                                    onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}/>
                                <div>
                                    <button onClick={lambda { saveEdit(); }}>Save</button>
                                    <button onClick={lambda { cancelEdit(); }}>Cancel</button>
                                </div>
                            </div> if editingId == jid(n) else
                                <div>
                                    <h3>{n.title}</h3>
                                    <p>{n.text}</p>
                                </div>
                            }
                            <div>
                                {<div>
                                    <button onClick={lambda { startEdit(n); }}>Edit</button>
                                    <button onClick={lambda { toggleFav(jid(n)); }}>
                                        {"★ Favorite" if n.favorite else "☆ Favorite"}
                                    </button>
                                    <button onClick={lambda { deleteNote(jid(n)); }}>Delete</button>
                                </div> if editingId != jid(n) else
                                    <div></div>
                                }
                            </div>
                        </div>
                        for n in notes
                    ]}
                </div>
            }
        </div>
    </div>
}
