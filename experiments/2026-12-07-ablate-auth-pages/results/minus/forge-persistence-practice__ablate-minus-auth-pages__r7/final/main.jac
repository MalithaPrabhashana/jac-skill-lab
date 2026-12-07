import from store {
    User, Note, create_user, login_user, add_note, list_notes,
    update_note, toggle_favorite, delete_note
}

def:pub app -> JsxElement {
    has current_user: User | None = None,
        notes: list[Note] = [],
        new_title: str = "",
        new_text: str = "",
        edit_id: str | None = None,
        edit_title: str = "",
        edit_text: str = "",
        error: str = "",
        auth_mode: str = "login",
        auth_username: str = "",
        auth_password: str = "";

    can with entry { }

    async def load_notes {
        if current_user is not None {
            notes = await list_notes(jid(current_user));
        }
    }

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        u: User | None = await login_user(auth_username.strip(), auth_password.strip());
        if u is None {
            error = "Login failed";
            return;
        }
        current_user = u;
        auth_username = "";
        auth_password = "";
        error = "";
        await load_notes();
    }

    async def handle_signup(e: FormEvent) {
        e.preventDefault();
        u: User | None = await create_user(auth_username.strip(), auth_password.strip());
        if u is None {
            error = "Sign up failed - username may be taken or password empty";
            return;
        }
        current_user = u;
        auth_username = "";
        auth_password = "";
        error = "";
        auth_mode = "login";
        await load_notes();
    }

    def handle_logout {
        current_user = None;
        notes = [];
        new_title = "";
        new_text = "";
        edit_id = None;
        error = "";
    }

    async def handle_add_note(e: FormEvent) {
        e.preventDefault();
        if current_user is None { return; }
        n: Note | None = await add_note(jid(current_user), new_title, new_text);
        if n is None {
            error = "Failed to add note";
            return;
        }
        error = "";
        new_title = "";
        new_text = "";
        await load_notes();
    }

    async def handle_save_edit(e: FormEvent) {
        e.preventDefault();
        if edit_id is None { return; }
        result: bool = await update_note(edit_id, edit_title, edit_text);
        if not result {
            error = "Failed to update note";
            return;
        }
        error = "";
        edit_id = None;
        edit_title = "";
        edit_text = "";
        await load_notes();
    }

    async def start_edit(note: Note) {
        edit_id = jid(note);
        edit_title = note.title;
        edit_text = note.text;
    }

    async def cancel_edit {
        edit_id = None;
        edit_title = "";
        edit_text = "";
    }

    async def handle_toggle_favorite(id: str) {
        result: bool = await toggle_favorite(id);
        if result {
            await load_notes();
        }
    }

    async def handle_delete(id: str) {
        result: bool = await delete_note(id);
        if result {
            await load_notes();
        }
    }

    if current_user is not None {
        return <div style={{"maxWidth": "800px", "margin": "20px auto", "fontFamily": "sans-serif"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "20px"}}>
                <h1>My Notes</h1>
                <button onClick={handle_logout} style={{"padding": "8px 16px", "background": "#dc3545", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>Log Out</button>
            </div>

            {error and <div style={{"color": "red", "marginBottom": "10px", "padding": "10px", "background": "#ffe6e6", "borderRadius": "3px"}}>{error}</div>}

            {edit_id is None and
                <div style={{"border": "1px solid #ddd", "padding": "15px", "marginBottom": "20px", "borderRadius": "5px", "background": "#f9f9f9"}}>
                    <h2 style={{"marginTop": "0"}}>Add New Note</h2>
                    <form onSubmit={handle_add_note}>
                        <input type="text" placeholder="Note title" value={new_title}
                            onChange={lambda (e: ChangeEvent) { new_title = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "3px"}}/>
                        <textarea placeholder="Note text" value={new_text}
                            onChange={lambda (e: ChangeEvent) { new_text = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "3px", "minHeight": "100px", "fontFamily": "sans-serif"}}/>
                        <button type="submit" style={{"padding": "8px 16px", "background": "#007bff", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>Add Note</button>
                    </form>
                </div>
            }

            {edit_id is not None and
                <div style={{"border": "1px solid #ddd", "padding": "15px", "marginBottom": "20px", "borderRadius": "5px", "background": "#fff3cd"}}>
                    <h2 style={{"marginTop": "0"}}>Edit Note</h2>
                    <form onSubmit={handle_save_edit}>
                        <input type="text" value={edit_title}
                            onChange={lambda (e: ChangeEvent) { edit_title = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "3px"}}/>
                        <textarea value={edit_text}
                            onChange={lambda (e: ChangeEvent) { edit_text = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "3px", "minHeight": "100px", "fontFamily": "sans-serif"}}/>
                        <div style={{"display": "flex", "gap": "10px"}}>
                            <button type="submit" style={{"padding": "8px 16px", "background": "#28a745", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>Save</button>
                            <button type="button" onClick={cancel_edit} style={{"padding": "8px 16px", "background": "#6c757d", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>Cancel</button>
                        </div>
                    </form>
                </div>
            }

            {len(notes) == 0 and edit_id is None and
                <p style={{"textAlign": "center", "color": "#999"}}>No notes yet. Add one above!</p>
            }

            {len(notes) > 0 and
                <div style={{"display": "grid", "gap": "15px"}}>
                    {[
                        <div key={jid(n)} style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "5px", "background": "white", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
                            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start"}}>
                                <div style={{"flex": "1"}}>
                                    <h3 style={{"margin": "0 0 8px 0", "color": "#333"}}>{n.title}</h3>
                                    <p style={{"margin": "0 0 10px 0", "color": "#666", "whiteSpace": "pre-wrap"}}>{n.text}</p>
                                </div>
                                <div style={{"marginLeft": "10px"}}>
                                    {n.favorite and <span style={{"color": "#ffd700", "fontSize": "20px"}}>⭐</span> or <span style={{"color": "#ccc", "fontSize": "20px", "cursor": "pointer"}} onClick={lambda { handle_toggle_favorite(jid(n)); }}>☆</span>}
                                </div>
                            </div>
                            <div style={{"display": "flex", "gap": "8px", "marginTop": "10px"}}>
                                <button onClick={lambda { start_edit(n); }} style={{"padding": "6px 12px", "background": "#17a2b8", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "fontSize": "14px"}}>Edit</button>
                                <button onClick={lambda { handle_delete(jid(n)); }} style={{"padding": "6px 12px", "background": "#dc3545", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "fontSize": "14px"}}>Delete</button>
                            </div>
                        </div>
                        for n in notes
                    ]}
                </div>
            }
        </div>;
    }
    return <div style={{"maxWidth": "400px", "margin": "50px auto", "fontFamily": "sans-serif"}}>
            <h1>Notes App</h1>
            <div style={{"border": "1px solid #ccc", "padding": "20px", "borderRadius": "5px"}}>
                {error and <div style={{"color": "red", "marginBottom": "10px"}}>{error}</div>}
                {<form onSubmit={handle_login}>
                    <div style={{"marginBottom": "10px"}}>
                        <label>Username</label>
                        <input type="text" value={auth_username}
                            onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
                    </div>
                    <div style={{"marginBottom": "15px"}}>
                        <label>Password</label>
                        <input type="password" value={auth_password}
                            onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
                    </div>
                    <button type="submit" style={{"width": "100%", "padding": "10px", "background": "#007bff", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>Log In</button>
                </form> if auth_mode == "login" else <form onSubmit={handle_signup}>
                    <div style={{"marginBottom": "10px"}}>
                        <label>Username</label>
                        <input type="text" value={auth_username}
                            onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
                    </div>
                    <div style={{"marginBottom": "15px"}}>
                        <label>Password</label>
                        <input type="password" value={auth_password}
                            onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }}
                            style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}/>
                    </div>
                    <button type="submit" style={{"width": "100%", "padding": "10px", "background": "#28a745", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>Sign Up</button>
                </form>}
                <div style={{"textAlign": "center", "marginTop": "10px"}}>
                    {<button onClick={lambda { auth_mode = "signup"; error = ""; }}
                        style={{"background": "none", "border": "none", "color": "#007bff", "cursor": "pointer", "textDecoration": "underline"}}>
                        Need an account?
                    </button> if auth_mode == "login" else <button onClick={lambda { auth_mode = "login"; error = ""; }}
                        style={{"background": "none", "border": "none", "color": "#007bff", "cursor": "pointer", "textDecoration": "underline"}}>
                        Have an account?
                    </button>}
                </div>
            </div>
        </div>;
}
