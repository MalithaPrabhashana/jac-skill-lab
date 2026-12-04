import from "@jac/runtime" { Link, useNavigate }
import from store { Note, list_notes, delete_note, toggle_favorite }

def NoteCard(note: Note, onDelete: Callable[[], None], onToggleFav: Callable[[], None]) -> JsxElement {
    starIcon: str = "☆";
    if note.is_favorite {
        starIcon = "⭐";
    }
    bgColor: str = "white";
    if note.is_favorite {
        bgColor = "#fffacd";
    }
    <div
        style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "1.5rem", "backgroundColor": bgColor, "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}
    >
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "0.5rem"}}>
            <h3 style={{"margin": "0", "flex": "1"}}>{note.title}</h3>
            <button
                onClick={lambda { onToggleFav(); }}
                style={{"fontSize": "1.5rem", "border": "none", "backgroundColor": "transparent", "cursor": "pointer", "padding": "0"}}
            >
                {starIcon}
            </button>
        </div>
        <p style={{"margin": "0.5rem 0", "color": "#666", "whiteSpace": "pre-wrap", "wordBreak": "break-word"}}>{note.text}</p>
        <div style={{"display": "flex", "gap": "0.5rem", "marginTop": "1rem"}}>
            <Link
                to={"/edit/" + jid(note)}
                style={{"padding": "0.5rem 1rem", "backgroundColor": "#0066cc", "color": "white", "textDecoration": "none", "borderRadius": "4px", "cursor": "pointer", "flex": "1", "textAlign": "center"}}
            >
                Edit
            </Link>
            <button
                onClick={lambda { onDelete(); }}
                style={{"padding": "0.5rem 1rem", "backgroundColor": "#cc0000", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
            >
                Delete
            </button>
        </div>
    </div>
}

def:pub HomePage -> JsxPage {
    has notes: list[Note] = [],
        showNewForm: bool = False,
        newTitle: str = "",
        newText: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        notes = await list_notes();
        notes = [n for n in notes];
        showNewForm = False;
        newTitle = "";
        newText = "";
    }

    async def addNote {
        if not newTitle.strip() or not newText.strip() {
            error = "Title and text are required";
            return;
        }
        result: any = None;
        result = await add_note(newTitle, newText);
        if result is None {
            error = "Failed to add note";
            return;
        }
        await load();
    }

    async def deleteNote(noteId: str) {
        await delete_note(noteId);
        await load();
    }

    async def toggleFavorite(noteId: str) {
        await toggle_favorite(noteId);
        await load();
    }

    <div>
        <div style={{"marginBottom": "2rem"}}>
            {not showNewForm and <button
                onClick={lambda { showNewForm = True; }}
                style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "cursor": "pointer"}}
            >
                + New Note
            </button>}
            {showNewForm and <div style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "1.5rem", "backgroundColor": "#f9f9f9"}}>
                <h3 style={{"marginTop": "0"}}>Create New Note</h3>
                <input
                    placeholder="Note title"
                    value={newTitle}
                    onChange={lambda (e: ChangeEvent) { newTitle = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "marginBottom": "1rem", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "1rem", "boxSizing": "border-box"}}
                />
                <textarea
                    placeholder="Note text"
                    value={newText}
                    onChange={lambda (e: ChangeEvent) { newText = e.target.value; }}
                    style={{"width": "100%", "padding": "0.75rem", "marginBottom": "1rem", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "1rem", "minHeight": "120px", "fontFamily": "inherit", "boxSizing": "border-box"}}
                />
                {error and <p style={{"color": "red", "margin": "0.5rem 0"}}>{error}</p>}
                <div style={{"display": "flex", "gap": "0.5rem"}}>
                    <button
                        onClick={lambda { addNote(); }}
                        style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                    >
                        Save
                    </button>
                    <button
                        onClick={lambda { showNewForm = False; newTitle = ""; newText = ""; error = ""; }}
                        style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#999", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                    >
                        Cancel
                    </button>
                </div>
            </div>}
        </div>

        {len(notes) == 0 and <div style={{"textAlign": "center", "color": "#999", "padding": "2rem"}}>
            <p>No notes yet. Create one to get started!</p>
        </div>}

        <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(250px, 1fr))", "gap": "1rem"}}>
            {[
                <NoteCard key={jid(note)} note={note} onDelete={lambda { deleteNote(jid(note)); }} onToggleFav={lambda { toggleFavorite(jid(note)); }} />
                for note in notes
            ]}
        </div>
    </div>
}
