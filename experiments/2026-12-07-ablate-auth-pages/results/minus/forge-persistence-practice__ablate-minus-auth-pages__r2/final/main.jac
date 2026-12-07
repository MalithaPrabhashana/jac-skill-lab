import from store {
    signup, login, get_user_name, add_note, list_notes,
    update_note, toggle_favorite, delete_note, get_note, Note
}

def:pub app -> JsxElement {
    has user_id: str | None = None,
        user_name: str = "",
        notes: list[Note] = [],
        show_login: bool = True,
        auth_error: str = "",
        email: str = "",
        password: str = "",
        confirm_password: str = "",
        name: str = "",

        editing_note_id: str | None = None,
        note_title: str = "",
        note_text: str = "",
        note_error: str = "";

    can with entry { load_notes(); }

    async def load_notes {
        if user_id is not None {
            notes = await list_notes(user_id);
            user_name = await get_user_name(user_id);
        }
    }

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        if not email.strip() or not password.strip() {
            auth_error = "Email and password required";
            return;
        }

        result: str | None = None;
        result = await login(email, password);

        if result is None {
            auth_error = "Invalid email or password";
            return;
        }

        user_id = result;
        auth_error = "";
        email = "";
        password = "";
        name = "";
        await load_notes();
    }

    async def handle_signup(e: FormEvent) {
        e.preventDefault();

        if not email.strip() or not password.strip() {
            auth_error = "Email and password required";
            return;
        }

        if password != confirm_password {
            auth_error = "Passwords don't match";
            return;
        }

        result: str | None = None;
        result = await signup(email, password, name);

        if result is None {
            auth_error = "Sign up failed (email may already exist)";
            return;
        }

        user_id = result;
        auth_error = "";
        email = "";
        password = "";
        confirm_password = "";
        name = "";
        await load_notes();
    }

    async def handle_add_note(e: FormEvent) {
        e.preventDefault();

        if not note_title.strip() or not note_text.strip() {
            note_error = "Title and text required";
            return;
        }

        if user_id is None { return; }

        if editing_note_id is not None {
            success: bool;
            success = await update_note(user_id, editing_note_id, note_title, note_text);
            if not success {
                note_error = "Failed to update note";
                return;
            }
        } else {
            result: str | None = None;
            result = await add_note(user_id, note_title, note_text);
            if result is None {
                note_error = "Failed to add note";
                return;
            }
        }

        note_title = "";
        note_text = "";
        note_error = "";
        editing_note_id = None;
        await load_notes();
    }

    async def start_edit(note_id: str) {
        if user_id is None { return; }
        note: Note | None = None;
        note = await get_note(user_id, note_id);
        if note is not None {
            editing_note_id = note_id;
            note_title = note.title;
            note_text = note.text;
        }
    }

    async def handle_favorite(note_id: str) {
        if user_id is None { return; }
        success: bool;
        success = await toggle_favorite(user_id, note_id);
        if success { await load_notes(); }
    }

    async def handle_delete(note_id: str) {
        if user_id is None { return; }
        success: bool;
        success = await delete_note(user_id, note_id);
        if success { await load_notes(); }
    }

    async def handle_logout {
        user_id = None;
        user_name = "";
        notes = [];
        email = "";
        password = "";
        confirm_password = "";
        name = "";
        note_title = "";
        note_text = "";
        note_error = "";
        editing_note_id = None;
        auth_error = "";
    }

    if user_id is None {
        return <div style={{"maxWidth": "400px", "margin": "50px auto", "fontFamily": "sans-serif"}}>
            <h1>{show_login and "Login" or "Sign Up"}</h1>
            {show_login and
                <form onSubmit={handle_login}>
                    <input type="email" placeholder="Email" value={email}
                        onChange={lambda (e: ChangeEvent) { email = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "margin": "8px 0"}} />
                    <input type="password" placeholder="Password" value={password}
                        onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "margin": "8px 0"}} />
                    <button type="submit" style={{"width": "100%", "padding": "10px", "background": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Login
                    </button>
                </form>
            or
                <form onSubmit={handle_signup}>
                    <input type="text" placeholder="Name (optional)" value={name}
                        onChange={lambda (e: ChangeEvent) { name = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "margin": "8px 0"}} />
                    <input type="email" placeholder="Email" value={email}
                        onChange={lambda (e: ChangeEvent) { email = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "margin": "8px 0"}} />
                    <input type="password" placeholder="Password" value={password}
                        onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "margin": "8px 0"}} />
                    <input type="password" placeholder="Confirm Password" value={confirm_password}
                        onChange={lambda (e: ChangeEvent) { confirm_password = e.target.value; }}
                        style={{"display": "block", "width": "100%", "padding": "8px", "margin": "8px 0"}} />
                    <button type="submit" style={{"width": "100%", "padding": "10px", "background": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Sign Up
                    </button>
                </form>
            }
            {auth_error and <p style={{"color": "red", "marginTop": "10px"}}>{auth_error}</p>}
            <button onClick={lambda { show_login = not show_login; }}
                style={{"width": "100%", "padding": "10px", "marginTop": "10px", "background": "#6c757d", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                {show_login and "Need an account?" or "Already have an account?"}
            </button>
        </div>;
    } else {
        return <div style={{"fontFamily": "sans-serif", "maxWidth": "800px", "margin": "0 auto", "padding": "20px"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px", "paddingBottom": "20px", "borderBottom": "2px solid #eee"}}>
                <h1 style={{"margin": "0"}}>My Notes</h1>
                <div>
                    {user_name and <span style={{"marginRight": "15px"}}>Hello, {user_name}!</span>}
                    <button onClick={handle_logout}
                        style={{"padding": "8px 16px", "background": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Logout
                    </button>
                </div>
            </div>
            <form onSubmit={handle_add_note} style={{"marginBottom": "30px", "padding": "20px", "background": "#f8f9fa", "borderRadius": "4px"}}>
                <h2 style={{"marginTop": "0"}}>{editing_note_id is None and "New Note" or "Edit Note"}</h2>
                <input type="text" placeholder="Note Title" value={note_title}
                    onChange={lambda (e: ChangeEvent) { note_title = e.target.value; }}
                    style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "16px", "boxSizing": "border-box"}} />
                <textarea placeholder="Note Text" value={note_text}
                    onChange={lambda (e: ChangeEvent) { note_text = e.target.value; }}
                    style={{"display": "block", "width": "100%", "padding": "10px", "marginBottom": "10px", "border": "1px solid #ccc", "borderRadius": "4px", "fontSize": "16px", "minHeight": "120px", "boxSizing": "border-box"}} />
                {note_error and <p style={{"color": "red", "margin": "10px 0"}}>{note_error}</p>}
                <div>
                    <button type="submit" style={{"padding": "10px 20px", "background": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "marginRight": "10px"}}>
                        {editing_note_id is None and "Add Note" or "Update Note"}
                    </button>
                    {editing_note_id is not None and
                        <button type="button" onClick={lambda { note_title = ""; note_text = ""; editing_note_id = None; note_error = ""; }}
                            style={{"padding": "10px 20px", "background": "#6c757d", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                            Cancel
                        </button>
                    }
                </div>
            </form>
            {len(notes) == 0 and
                <p style={{"textAlign": "center", "color": "#999", "padding": "40px"}}>No notes yet. Create one to get started!</p>
            or
                <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                    {[
                        <li key={jid(n)} style={{"marginBottom": "15px", "padding": "15px", "background": "white", "border": "1px solid #ddd", "borderRadius": "4px", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
                            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                                <div style={{"flex": "1"}}>
                                    <h3 style={{"margin": "0 0 8px 0", "color": "#333"}}>{n.is_favorite and "⭐ " or ""}{n.title}</h3>
                                    <p style={{"margin": "0", "color": "#666", "whiteSpace": "pre-wrap", "lineHeight": "1.5"}}>{n.text}</p>
                                </div>
                            </div>
                            <div style={{"display": "flex", "gap": "8px"}}>
                                <button onClick={lambda { handle_favorite(jid(n)); }}
                                    style={{"padding": "6px 12px", "background": n.is_favorite and "#ffc107" or "#e9ecef", "border": "1px solid #ddd", "borderRadius": "4px", "cursor": "pointer"}}>
                                    {n.is_favorite and "★ Favorite" or "☆ Favorite"}
                                </button>
                                <button onClick={lambda { start_edit(jid(n)); }}
                                    style={{"padding": "6px 12px", "background": "#17a2b8", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                    Edit
                                </button>
                                <button onClick={lambda { handle_delete(jid(n)); }}
                                    style={{"padding": "6px 12px", "background": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                    Delete
                                </button>
                            </div>
                        </li>
                        for n in notes
                    ]}
                </ul>
            }
        </div>;
    }
}
