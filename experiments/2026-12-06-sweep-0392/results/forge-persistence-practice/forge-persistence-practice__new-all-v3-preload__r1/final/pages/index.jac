import from "@jac/runtime" { useNavigate, jacIsLoggedIn }
import from store { Note, add_note, list_notes, update_note, toggle_favorite, delete_note }

def:pub IndexPage -> JsxPage {
    has notes: list[Note] = [],
        title: str = "",
        text: str = "",
        error: str = "",
        editingId: str | None = None,
        editTitle: str = "",
        editText: str = "";

    nav = useNavigate();

    can with entry {
        if not jacIsLoggedIn() {
            nav("/login");
            return;
        }
        load();
    }

    async def load {
        notes = await list_notes();
    }

    async def addNote(e: FormEvent) {
        e.preventDefault();
        if not title.strip() or not text.strip() {
            error = "Title and text are required";
            return;
        }
        made: Note | None = None;
        made = await add_note(title, text);
        if made is None {
            error = "Failed to add note";
            return;
        }
        error = "";
        title = "";
        text = "";
        await load();
    }

    async def startEdit(note: Note) {
        editingId = jid(note);
        editTitle = note.title;
        editText = note.text;
    }

    async def saveEdit {
        if not editTitle.strip() or not editText.strip() {
            error = "Title and text are required";
            return;
        }
        if editingId is None {
            error = "No note selected";
            return;
        }
        ok: bool = False;
        ok = await update_note(editingId, editTitle, editText);
        if not ok {
            error = "Failed to update note";
            return;
        }
        error = "";
        editingId = None;
        await load();
    }

    async def cancelEdit {
        editingId = None;
    }

    async def toggleFav(note: Note) {
        ok: bool = False;
        ok = await toggle_favorite(jid(note));
        if ok {
            await load();
        }
    }

    async def removeNote(note: Note) {
        ok: bool = False;
        ok = await delete_note(jid(note));
        if ok {
            await load();
        }
    }

    <div style={{ padding: "2rem", maxWidth: "800px", margin: "0 auto" }}>
        <div style={{
            backgroundColor: "white",
            padding: "2rem",
            borderRadius: "8px",
            boxShadow: "0 2px 8px rgba(0,0,0,0.1)",
            marginBottom: "2rem"
        }}>
            <h2 style={{ color: "#2c3e50", marginTop: 0 }}>Add a new note</h2>
            <form onSubmit={addNote}>
                <input placeholder="Title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{
                        width: "100%",
                        padding: "0.75rem",
                        marginBottom: "1rem",
                        border: "1px solid #bdc3c7",
                        borderRadius: "4px",
                        fontSize: "1rem",
                        boxSizing: "border-box"
                    }}/>
                <textarea placeholder="Note text" value={text}
                    onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    style={{
                        width: "100%",
                        padding: "0.75rem",
                        marginBottom: "1rem",
                        border: "1px solid #bdc3c7",
                        borderRadius: "4px",
                        fontSize: "1rem",
                        minHeight: "100px",
                        boxSizing: "border-box",
                        fontFamily: "inherit"
                    }}/>
                {error and <p style={{
                    color: "#e74c3c",
                    marginBottom: "1rem",
                    padding: "0.75rem",
                    backgroundColor: "#fadbd8",
                    borderRadius: "4px"
                }}>{error}</p>}
                <button type="submit"
                    style={{
                        padding: "0.75rem 1.5rem",
                        backgroundColor: "#27ae60",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer",
                        fontSize: "1rem",
                        fontWeight: "bold"
                    }}>
                    Add Note
                </button>
            </form>
        </div>

        <div style={{ display: "grid", gap: "1rem" }}>
            {[
                <div key={jid(n)} style={{
                    backgroundColor: "white",
                    padding: "1.5rem",
                    borderRadius: "8px",
                    boxShadow: "0 2px 8px rgba(0,0,0,0.1)",
                    borderLeft: (n.favorite and "4px solid #f39c12") or "4px solid #bdc3c7"
                }}>
                    {editingId == jid(n) and <div>
                        <input placeholder="Title" value={editTitle}
                            onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}
                            style={{
                                width: "100%",
                                padding: "0.75rem",
                                marginBottom: "1rem",
                                border: "1px solid #bdc3c7",
                                borderRadius: "4px",
                                fontSize: "1rem",
                                boxSizing: "border-box"
                            }}/>
                        <textarea placeholder="Note text" value={editText}
                            onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}
                            style={{
                                width: "100%",
                                padding: "0.75rem",
                                marginBottom: "1rem",
                                border: "1px solid #bdc3c7",
                                borderRadius: "4px",
                                fontSize: "1rem",
                                minHeight: "100px",
                                boxSizing: "border-box",
                                fontFamily: "inherit"
                            }}/>
                        <div style={{ display: "flex", gap: "0.5rem" }}>
                            <button onClick={lambda { saveEdit(); }}
                                style={{
                                    padding: "0.5rem 1rem",
                                    backgroundColor: "#27ae60",
                                    color: "white",
                                    border: "none",
                                    borderRadius: "4px",
                                    cursor: "pointer"
                                }}>
                                Save
                            </button>
                            <button onClick={lambda { cancelEdit(); }}
                                style={{
                                    padding: "0.5rem 1rem",
                                    backgroundColor: "#95a5a6",
                                    color: "white",
                                    border: "none",
                                    borderRadius: "4px",
                                    cursor: "pointer"
                                }}>
                                Cancel
                            </button>
                        </div>
                    </div>}
                    {editingId != jid(n) and <div>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "1rem" }}>
                            <h3 style={{ margin: 0, color: "#2c3e50" }}>{n.title}</h3>
                            <button onClick={lambda { toggleFav(n); }}
                                style={{
                                    backgroundColor: "transparent",
                                    border: "none",
                                    fontSize: "1.5rem",
                                    cursor: "pointer",
                                    padding: 0
                                }}>
                                {n.favorite and "⭐"}
                                {not n.favorite and "☆"}
                            </button>
                        </div>
                        <p style={{ color: "#555", whiteSpace: "pre-wrap", marginBottom: "1rem" }}>{n.text}</p>
                        <div style={{ display: "flex", gap: "0.5rem" }}>
                            <button onClick={lambda { startEdit(n); }}
                                style={{
                                    padding: "0.5rem 1rem",
                                    backgroundColor: "#3498db",
                                    color: "white",
                                    border: "none",
                                    borderRadius: "4px",
                                    cursor: "pointer"
                                }}>
                                Edit
                            </button>
                            <button onClick={lambda { removeNote(n); }}
                                style={{
                                    padding: "0.5rem 1rem",
                                    backgroundColor: "#e74c3c",
                                    color: "white",
                                    border: "none",
                                    borderRadius: "4px",
                                    cursor: "pointer"
                                }}>
                                Delete
                            </button>
                        </div>
                    </div>}
                </div>
                for n in notes
            ]}
        </div>

        {len(notes) == 0 and not editingId and <div style={{
            textAlign: "center",
            padding: "3rem",
            color: "#7f8c8d",
            fontSize: "1.1rem"
        }}>
            No notes yet. Create one to get started!
        </div>}
    </div>
}
