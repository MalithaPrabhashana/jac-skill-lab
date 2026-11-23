import from store {
    User, Note, signup, login, get_user_by_id,
    add_note, get_user_notes, get_note, update_note,
    toggle_favorite, delete_note
}

def:pub app -> JsxElement {
    has current_user: User | None = None,
        notes: list[Note] = [],
        editing_id: str | None = None,
        editing_title: str = "",
        editing_text: str = "",
        email: str = "",
        password: str = "",
        create_title: str = "",
        create_text: str = "",
        error: str = "",
        is_signup: bool = False;

    async def load_notes {
        if current_user {
            notes = await get_user_notes(jid(current_user));
        }
    }

    async def handle_signup(e: FormEvent) {
        e.preventDefault();
        error = "";

        if not email.strip() or not password.strip() {
            error = "Email and password are required";
            return;
        }

        user = await signup(email, password);
        if user is None {
            error = "Email already exists or invalid input";
            return;
        }

        current_user = user;
        email = "";
        password = "";
        await load_notes();
        is_signup = False;
    }

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        error = "";

        if not email.strip() or not password.strip() {
            error = "Email and password are required";
            return;
        }

        user = await login(email, password);
        if user is None {
            error = "Invalid email or password";
            return;
        }

        current_user = user;
        email = "";
        password = "";
        await load_notes();
        is_signup = False;
    }

    async def handle_logout {
        current_user = None;
        notes = [];
        email = "";
        password = "";
        error = "";
        is_signup = False;
    }

    async def handle_create(e: FormEvent) {
        e.preventDefault();
        error = "";

        if not create_title.strip() {
            error = "Title is required";
            return;
        }

        if not current_user { return; }

        note = await add_note(jid(current_user), create_title, create_text);
        if note is None {
            error = "Failed to create note";
            return;
        }

        create_title = "";
        create_text = "";
        await load_notes();
    }

    async def start_edit(note: Note) {
        editing_id = jid(note);
        editing_title = note.title;
        editing_text = note.text;
        error = "";
    }

    async def handle_update(e: FormEvent) {
        e.preventDefault();
        error = "";

        if not editing_title.strip() {
            error = "Title is required";
            return;
        }

        if not current_user or not editing_id { return; }

        note = await update_note(jid(current_user), editing_id, editing_title, editing_text);
        if note is None {
            error = "Failed to update note";
            return;
        }

        editing_id = None;
        editing_title = "";
        editing_text = "";
        await load_notes();
    }

    async def handle_cancel_edit {
        editing_id = None;
        editing_title = "";
        editing_text = "";
        error = "";
    }

    async def handle_toggle_favorite(note_id: str) {
        if not current_user { return; }
        await toggle_favorite(jid(current_user), note_id);
        await load_notes();
    }

    async def handle_delete(note_id: str) {
        if not current_user { return; }
        success = await delete_note(jid(current_user), note_id);
        if success {
            await load_notes();
        }
    }

    def render_button_text -> str {
        return "Sign Up" if is_signup else "Log In";
    }

    def render_toggle_text -> str {
        return "Already have an account? Log In" if is_signup else "Don't have an account? Sign Up";
    }

    if not current_user {
        return <div className="auth-container">
            <h1>Keep Notes</h1>
            {error and <div className="error">{error}</div>}

            <form onSubmit={lambda (e: FormEvent) {
                if is_signup { handle_signup(e); } else { handle_login(e); }
            }}>
                <div className="form-group">
                    <label>Email: </label>
                    <input
                        type="email"
                        placeholder="your@email.com"
                        value={email}
                        onChange={lambda (e: ChangeEvent) { email = e.target.value; }}
                    />
                </div>
                <div className="form-group">
                    <label>Password: </label>
                    <input
                        type="password"
                        placeholder="password"
                        value={password}
                        onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                    />
                </div>
                <button type="submit" className="btn-primary">
                    {render_button_text()}
                </button>
            </form>

            <button
                onClick={lambda { is_signup = not is_signup; error = ""; }}
                className="btn-secondary"
            >
                {render_toggle_text()}
            </button>
        </div>;
    }
    return <div className="app-container">
            <div className="header">
                <h1>Keep Notes</h1>
                <div className="user-info">
                    <span className="email">{current_user.email}</span>
                    <button onClick={lambda { handle_logout(); }} className="btn-logout">
                        Log Out
                    </button>
                </div>
            </div>

            {error and <div className="error">{error}</div>}

            {editing_id is None and <div className="note-form">
                <h2>New Note</h2>
                <form onSubmit={lambda (e: FormEvent) { handle_create(e); }}>
                    <input
                        type="text"
                        placeholder="Note title"
                        value={create_title}
                        onChange={lambda (e: ChangeEvent) { create_title = e.target.value; }}
                        className="input-title"
                    />
                    <textarea
                        placeholder="Note text"
                        value={create_text}
                        onChange={lambda (e: ChangeEvent) { create_text = e.target.value; }}
                        className="input-text"
                    />
                    <button type="submit" className="btn-primary">
                        Create Note
                    </button>
                </form>
            </div>}

            {editing_id is not None and <div className="note-form">
                <h2>Edit Note</h2>
                <form onSubmit={lambda (e: FormEvent) { handle_update(e); }}>
                    <input
                        type="text"
                        placeholder="Note title"
                        value={editing_title}
                        onChange={lambda (e: ChangeEvent) { editing_title = e.target.value; }}
                        className="input-title"
                    />
                    <textarea
                        placeholder="Note text"
                        value={editing_text}
                        onChange={lambda (e: ChangeEvent) { editing_text = e.target.value; }}
                        className="input-text"
                    />
                    <button type="submit" className="btn-primary">
                        Update Note
                    </button>
                    <button
                        type="button"
                        onClick={lambda { handle_cancel_edit(); }}
                        className="btn-secondary"
                    >
                        Cancel
                    </button>
                </form>
            </div>}

            <div className="notes-section">
                <h2>Your Notes ({len(notes)})</h2>
                {len(notes) == 0 and <p className="no-notes">No notes yet. Create one above!</p>}
                {len(notes) != 0 and <ul className="notes-list">
                    {[
                        <li key={jid(n)} className={"note-item favorite" if n.favorite else "note-item"}>
                            <div className="note-content">
                                <h3>{n.title}</h3>
                                <p className="note-text">{n.text}</p>
                            </div>
                            <div className="note-actions">
                                <button
                                    onClick={lambda { handle_toggle_favorite(jid(n)); }}
                                    className={"btn-favorite active" if n.favorite else "btn-favorite"}
                                >
                                    {"★" if n.favorite else "☆"}
                                </button>
                                <button
                                    onClick={lambda { start_edit(n); }}
                                    className="btn-edit"
                                >
                                    Edit
                                </button>
                                <button
                                    onClick={lambda { handle_delete(jid(n)); }}
                                    className="btn-delete"
                                >
                                    Delete
                                </button>
                            </div>
                        </li>
                        for n in notes
                    ]}
                </ul>}
            </div>
        </div>;
}
