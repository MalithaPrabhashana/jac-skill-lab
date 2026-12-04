import from "@jac/runtime" { Link }
import from store {
    Note,
    list_notes,
    add_note,
    get_note,
    update_note,
    delete_note,
    toggle_favorite
}

def:pub NotesPage -> JsxPage {
    has notes: list[Note] = [],
        selectedNoteId: str | None = None,
        selectedNote: Note | None = None,
        newTitle: str = "",
        newText: str = "",
        editTitle: str = "",
        editText: str = "",
        isEditing: bool = False,
        error: str = "";

    can with [] entry {
        load();
    }

    async def load {
        notes = await list_notes();
        selectedNoteId = None;
        selectedNote = None;
        editTitle = "";
        editText = "";
        isEditing = False;
        error = "";
        newTitle = "";
        newText = "";
    }

    async def addNote(e: FormEvent) {
        e.preventDefault();
        error = "";
        made: Note | None = None;
        made = await add_note(newTitle, newText);
        if made is None {
            error = "Title and text are required";
            return;
        }
        newTitle = "";
        newText = "";
        await load();
    }

    async def selectNote(noteId: str) {
        selectedNoteId = noteId;
        selectedNote = await get_note(noteId);
        if selectedNote is not None {
            editTitle = selectedNote.title;
            editText = selectedNote.text;
            isEditing = False;
            error = "";
        }
    }

    async def saveEdit(e: FormEvent) {
        e.preventDefault();
        error = "";
        if selectedNoteId is None {
            return;
        }
        ok: bool = False;
        ok = await update_note(selectedNoteId, editTitle, editText);
        if not ok {
            error = "Failed to update note";
            return;
        }
        isEditing = False;
        await load();
        if selectedNoteId is not None {
            await selectNote(selectedNoteId);
        }
    }

    async def deleteSelected {
        if selectedNoteId is None {
            return;
        }
        ok: bool = False;
        ok = await delete_note(selectedNoteId);
        await load();
    }

    async def toggleFav(noteId: str) {
        ok: bool = False;
        ok = await toggle_favorite(noteId);
        await load();
        if selectedNoteId == noteId {
            await selectNote(noteId);
        }
    }

    <div style={{display: "grid", gridTemplateColumns: "300px 1fr", gap: "20px", minHeight: "80vh"}}>
        # Left sidebar: notes list and new note form
        <div>
            <h3 style={{marginTop: "0"}}>New Note</h3>
            <form onSubmit={addNote} style={{display: "flex", flexDirection: "column", gap: "10px"}}>
                <input
                    placeholder="Title"
                    value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                    style={{padding: "8px", border: "1px solid #ccc", borderRadius: "4px"}}
                />
                <textarea
                    placeholder="Note text"
                    value={newText}
                    onChange={lambda (e: ChangeEvent) { newText = e.target.value; }}
                    style={{
                        padding: "8px",
                        border: "1px solid #ccc",
                        borderRadius: "4px",
                        minHeight: "80px",
                        fontFamily: "inherit",
                        resize: "vertical"
                    }}
                />
                <button
                    type="submit"
                    style={{
                        padding: "10px",
                        backgroundColor: "#1976d2",
                        color: "white",
                        border: "none",
                        borderRadius: "4px",
                        cursor: "pointer"
                    }}
                >
                    Add Note
                </button>
            </form>

            {error and <p style={{color: "#d32f2f", marginTop: "10px"}}>{error}</p>}

            <h3 style={{marginTop: "30px"}}>My Notes</h3>
            <div style={{display: "flex", flexDirection: "column", gap: "8px"}}>
                {len(notes) == 0 and <p style={{color: "#666"}}>No notes yet</p>}
                {[
                    <div
                        key={jid(n)}
                        onClick={lambda { selectNote(jid(n)); }}
                        style={{
                            padding: "12px",
                            backgroundColor: "#e3f2fd" if selectedNoteId == jid(n) else "#f5f5f5",
                            border: "1px solid #ddd",
                            borderRadius: "4px",
                            cursor: "pointer",
                            display: "flex",
                            justifyContent: "space-between",
                            alignItems: "start"
                        }}
                    >
                        <div style={{flex: "1", overflow: "hidden"}}>
                            <div style={{fontWeight: "bold", whiteSpace: "nowrap", textOverflow: "ellipsis", overflow: "hidden"}}>
                                {n.title}
                            </div>
                            <div style={{fontSize: "0.85em", color: "#666", whiteSpace: "nowrap", textOverflow: "ellipsis", overflow: "hidden"}}>
                                {n.text}
                            </div>
                        </div>
                        <div
                            onClick={lambda {
                                toggleFav(jid(n));
                            }}
                            style={{
                                fontSize: "1.2em",
                                marginLeft: "8px",
                                cursor: "pointer"
                            }}
                        >
                            {"⭐" if n.is_favorite else "☆"}
                        </div>
                    </div>
                    for n in notes
                ]}
            </div>
        </div>

        # Right panel: note details and editor
        <div>
            {selectedNote is None and <div style={{color: "#666", fontSize: "1.1em"}}>
                Select a note to view or edit
            </div>}

            {selectedNote is not None and <div>
                {not isEditing and <div>
                    <div style={{display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "20px"}}>
                        <h2 style={{margin: "0"}}>
                            {"⭐ " if selectedNote.is_favorite else ""}{selectedNote.title}
                        </h2>
                        <button
                            onClick={lambda { toggleFav(jid(selectedNote)); }}
                            style={{
                                padding: "8px 16px",
                                backgroundColor: "#fbc02d" if selectedNote.is_favorite else "#f5f5f5",
                                border: "1px solid #ddd",
                                borderRadius: "4px",
                                cursor: "pointer"
                            }}
                        >
                            {"⭐ Favorite" if selectedNote.is_favorite else "☆ Add to Favorites"}
                        </button>
                    </div>
                    <div style={{
                        backgroundColor: "#f9f9f9",
                        padding: "15px",
                        borderRadius: "4px",
                        minHeight: "200px",
                        lineHeight: "1.6",
                        whiteSpace: "pre-wrap",
                        wordBreak: "break-word",
                        marginBottom: "20px"
                    }}>
                        {selectedNote.text}
                    </div>
                    <div style={{display: "flex", gap: "10px"}}>
                        <button
                            onClick={lambda { isEditing = True; }}
                            style={{
                                padding: "10px 16px",
                                backgroundColor: "#1976d2",
                                color: "white",
                                border: "none",
                                borderRadius: "4px",
                                cursor: "pointer"
                            }}
                        >
                            Edit
                        </button>
                        <button
                            onClick={lambda { deleteSelected(); }}
                            style={{
                                padding: "10px 16px",
                                backgroundColor: "#d32f2f",
                                color: "white",
                                border: "none",
                                borderRadius: "4px",
                                cursor: "pointer"
                            }}
                        >
                            Delete
                        </button>
                    </div>
                </div>}

                {isEditing and <form onSubmit={saveEdit} style={{display: "flex", flexDirection: "column", gap: "15px"}}>
                    <div>
                        <label style={{display: "block", marginBottom: "5px", fontWeight: "bold"}}>Title</label>
                        <input
                            value={editTitle}
                            onChange={lambda (e: ChangeEvent) { editTitle = e.target.value; }}
                            style={{
                                width: "100%",
                                padding: "10px",
                                border: "1px solid #ccc",
                                borderRadius: "4px",
                                boxSizing: "border-box"
                            }}
                        />
                    </div>
                    <div>
                        <label style={{display: "block", marginBottom: "5px", fontWeight: "bold"}}>Text</label>
                        <textarea
                            value={editText}
                            onChange={lambda (e: ChangeEvent) { editText = e.target.value; }}
                            style={{
                                width: "100%",
                                padding: "10px",
                                border: "1px solid #ccc",
                                borderRadius: "4px",
                                boxSizing: "border-box",
                                minHeight: "300px",
                                fontFamily: "inherit",
                                resize: "vertical"
                            }}
                        />
                    </div>
                    {error and <p style={{color: "#d32f2f"}}>{error}</p>}
                    <div style={{display: "flex", gap: "10px"}}>
                        <button
                            type="submit"
                            style={{
                                padding: "10px 16px",
                                backgroundColor: "#388e3c",
                                color: "white",
                                border: "none",
                                borderRadius: "4px",
                                cursor: "pointer"
                            }}
                        >
                            Save
                        </button>
                        <button
                            type="button"
                            onClick={lambda { isEditing = False; }}
                            style={{
                                padding: "10px 16px",
                                backgroundColor: "#f5f5f5",
                                border: "1px solid #ddd",
                                borderRadius: "4px",
                                cursor: "pointer"
                            }}
                        >
                            Cancel
                        </button>
                    </div>
                </form>}
            </div>}
        </div>
    </div>
}
