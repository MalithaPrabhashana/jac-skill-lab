import from store { User, Note, create_user, authenticate, add_note, get_user_notes, update_note, toggle_favorite, delete_note }

def:pub app -> JsxElement {
    has current_user: User | None = None,
        auth_username: str = "",
        auth_password: str = "",
        auth_error: str = "",
        notes: list[Note] = [],
        new_title: str = "",
        new_text: str = "",
        edit_note: Note | None = None,
        edit_title: str = "",
        edit_text: str = "";

    async def handle_auth(e: FormEvent) {
        e.preventDefault();
        auth_error = "";
        user = await authenticate(auth_username, auth_password);
        if user is None {
            user = await create_user(auth_username, auth_password);
        }
        if user is None {
            auth_error = "Failed";
            return;
        }
        current_user = user;
        auth_username = "";
        auth_password = "";
        await load_notes();
    }

    async def load_notes {
        if current_user is not None {
            notes = await get_user_notes(current_user);
        }
    }

    async def handle_create(e: FormEvent) {
        e.preventDefault();
        if current_user is None or not new_title.strip() or not new_text.strip() { return; }
        await add_note(current_user, new_title, new_text);
        new_title = "";
        new_text = "";
        await load_notes();
    }

    async def handle_delete(note: Note) {
        await delete_note(note);
        await load_notes();
    }

    async def start_edit(note: Note) {
        edit_note = note;
        edit_title = note.title;
        edit_text = note.text;
    }

    async def handle_edit(e: FormEvent) {
        e.preventDefault();
        if edit_note is not None and edit_title.strip() and edit_text.strip() {
            await update_note(edit_note, edit_title, edit_text);
            edit_note = None;
            await load_notes();
        }
    }

    async def handle_favorite(note: Note) {
        await toggle_favorite(note);
        await load_notes();
    }

    async def logout {
        current_user = None;
        notes = [];
        auth_username = "";
        auth_password = "";
    }

    if current_user is None {
        return <div style={dict(maxWidth="400px", margin="auto", padding="40px", fontFamily="sans-serif")}>
            <h1>Notes App</h1>
            <form onSubmit={handle_auth} style={dict(display="flex", flexDirection="column", gap="10px")}>
                <input placeholder="Username" value={auth_username} onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }} style={dict(padding="10px")} />
                <input type="password" placeholder="Password" value={auth_password} onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }} style={dict(padding="10px")} />
                <button type="submit" style={dict(padding="10px", backgroundColor="#4CAF50", color="white", border="none", cursor="pointer")}>Login/Signup</button>
                {auth_error and <p style={dict(color="red")}>{auth_error}</p>}
            </form>
        </div>;
    }

    return <div style={dict(maxWidth="900px", margin="auto", padding="20px", fontFamily="sans-serif")}>
        <div style={dict(marginBottom="30px", display="flex", justifyContent="space-between")}>
            <h1>My Notes</h1>
            <div>
                <span>User: <strong>{current_user.username}</strong> </span>
                <button onClick={logout} style={dict(padding="8px 16px", backgroundColor="#f44336", color="white", border="none", cursor="pointer")}>Logout</button>
            </div>
        </div>

        <div style={dict(display="grid", gridTemplateColumns="1fr 1fr", gap="20px", marginBottom="30px")}>
            <div style={dict(backgroundColor="#f5f5f5", padding="15px", borderRadius="8px")}>
                <h2>Add Note</h2>
                <form onSubmit={handle_create} style={dict(display="flex", flexDirection="column", gap="10px")}>
                    <input placeholder="Title" value={new_title} onChange={lambda (e: ChangeEvent) { new_title = e.target.value; }} style={dict(padding="8px")} />
                    <textarea placeholder="Text" value={new_text} onChange={lambda (e: ChangeEvent) { new_text = e.target.value; }} style={dict(padding="8px", minHeight="100px")} />
                    <button type="submit" style={dict(padding="8px", backgroundColor="#4CAF50", color="white", border="none", cursor="pointer")}>Add</button>
                </form>
            </div>

            {edit_note is not None and
                <div style={dict(backgroundColor="#fff3cd", padding="15px", borderRadius="8px")}>
                    <h2>Edit Note</h2>
                    <form onSubmit={handle_edit} style={dict(display="flex", flexDirection="column", gap="10px")}>
                        <input placeholder="Title" value={edit_title} onChange={lambda (e: ChangeEvent) { edit_title = e.target.value; }} style={dict(padding="8px")} />
                        <textarea placeholder="Text" value={edit_text} onChange={lambda (e: ChangeEvent) { edit_text = e.target.value; }} style={dict(padding="8px", minHeight="100px")} />
                        <div style={dict(display="flex", gap="10px")}>
                            <button type="submit" style={dict(padding="8px", backgroundColor="#4CAF50", color="white", border="none", cursor="pointer", flex="1")}>Save</button>
                            <button type="button" onClick={lambda { edit_note = None; }} style={dict(padding="8px", backgroundColor="#999", color="white", border="none", cursor="pointer", flex="1")}>Cancel</button>
                        </div>
                    </form>
                </div>
            }
        </div>

        <div>
            <h2>Notes ({len(notes)})</h2>
            {len(notes) == 0 and <p>No notes yet!</p>}
            {len(notes) > 0 and render_note_list(notes, handle_favorite, start_edit, handle_delete)}
        </div>
    </div>;
}

def render_note_list(ns: list[Note], fav_fn: Callable[[Note], None], edit_fn: Callable[[Note], None], del_fn: Callable[[Note], None]) -> JsxElement {
    items = [];
    for note in ns {
        items.append(<div key={jid(note)} style={dict(backgroundColor="white", padding="15px", marginBottom="15px", border="1px solid #ddd", borderRadius="4px")}>
            <h3 style={dict(margin="0 0 10px 0")}>
                {note.is_favorite and "⭐ " or ""}{note.title}
            </h3>
            <p style={dict(margin="0 0 10px 0", whiteSpace="preWrap")}>{note.text}</p>
            <div style={dict(display="flex", gap="8px")}>
                <button onClick={lambda { fav_fn(note); }} style={dict(padding="6px 12px", backgroundColor=note.is_favorite and "#ffc107" or "#ddd", border="none", cursor="pointer")}>
                    {note.is_favorite and "★" or "☆"}
                </button>
                <button onClick={lambda { edit_fn(note); }} style={dict(padding="6px 12px", backgroundColor="#2196F3", color="white", border="none", cursor="pointer")}>
                    Edit
                </button>
                <button onClick={lambda { del_fn(note); }} style={dict(padding="6px 12px", backgroundColor="#f44336", color="white", border="none", cursor="pointer")}>
                    Delete
                </button>
            </div>
        </div>);
    }
    return <div>{items}</div>;
}
