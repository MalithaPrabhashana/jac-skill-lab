node User {
    has username: str,
        password_hash: str;
}

node Note {
    has user_id: str,
        title: str,
        text: str,
        is_favorite: bool = False;
}

def:pub signup(username: str, password: str) -> dict[str, any] {
    username = username.strip();
    password = password.strip();

    if not username or not password {
        return {"success": False, "error": "Username and password required"};
    }

    if len(username) < 3 {
        return {"success": False, "error": "Username must be at least 3 characters"};
    }

    for user in [root -->][?:User] {
        if user.username == username {
            return {"success": False, "error": "Username already exists"};
        }
    }

    user = root ++> User(username=username, password_hash=password);
    return {"success": True, "user_id": jid(user), "username": username};
}

def:pub login(username: str, password: str) -> dict[str, any] {
    username = username.strip();
    password = password.strip();

    for user in [root -->][?:User] {
        if user.username == username {
            if user.password_hash == password {
                return {"success": True, "user_id": jid(user), "username": username};
            }
        }
    }
    return {"success": False, "error": "Invalid credentials"};
}

def:pub add_note(user_id: str, title: str, text: str) -> dict[str, any] {
    title = title.strip();
    text = text.strip();

    if not title or not text {
        return {"success": False, "error": "Title and text required"};
    }

    for user in [root -->][?:User] {
        if jid(user) == user_id {
            note = root ++> Note(user_id=user_id, title=title, text=text, is_favorite=False);
            return {
                "success": True,
                "note_id": jid(note),
                "title": note.title,
                "text": note.text,
                "is_favorite": note.is_favorite
            };
        }
    }
    return {"success": False, "error": "User not found"};
}

def:pub list_notes(user_id: str) -> list[dict[str, any]] {
    notes_list = [];
    for note in [root -->][?:Note] {
        if note.user_id == user_id {
            notes_list.append({
                "note_id": jid(note),
                "title": note.title,
                "text": note.text,
                "is_favorite": note.is_favorite
            });
        }
    }
    return notes_list;
}

def:pub update_note(user_id: str, note_id: str, title: str, text: str) -> dict[str, any] {
    title = title.strip();
    text = text.strip();

    if not title or not text {
        return {"success": False, "error": "Title and text required"};
    }

    for note in [root -->][?:Note] {
        if note.user_id == user_id and jid(note) == note_id {
            note.title = title;
            note.text = text;
            return {
                "success": True,
                "note_id": jid(note),
                "title": note.title,
                "text": note.text,
                "is_favorite": note.is_favorite
            };
        }
    }
    return {"success": False, "error": "Note or user not found"};
}

def:pub toggle_favorite(user_id: str, note_id: str) -> dict[str, any] {
    for note in [root -->][?:Note] {
        if note.user_id == user_id and jid(note) == note_id {
            note.is_favorite = not note.is_favorite;
            return {
                "success": True,
                "note_id": jid(note),
                "is_favorite": note.is_favorite
            };
        }
    }
    return {"success": False, "error": "Note or user not found"};
}

def:pub delete_note(user_id: str, note_id: str) -> dict[str, any] {
    for note in [root -->][?:Note] {
        if note.user_id == user_id and jid(note) == note_id {
            del note;
            return {"success": True};
        }
    }
    return {"success": False, "error": "Note or user not found"};
}

def:pub app -> JsxElement {
    has user_id: str = "",
        username: str = "",
        auth_error: str = "",
        sign_up_mode: bool = False,
        notes: list[dict[str, any]] = [],
        show_editor: bool = False,
        editing_note_id: str = "",
        editor_title: str = "",
        editor_text: str = "",
        editor_error: str = "",
        auth_username: str = "",
        auth_password: str = "";

    can with entry { }

    async def load_notes {
        if not user_id { return; }
        notes = await list_notes(user_id);
    }

    async def handle_signup(username_input: str, password_input: str) {
        auth_error = "";
        result = await signup(username_input, password_input);
        if result.get("success", False) {
            user_id = result.get("user_id", "");
            username = result.get("username", "");
            sign_up_mode = False;
            auth_error = "";
            auth_username = "";
            auth_password = "";
            await load_notes();
        } else {
            auth_error = result.get("error", "");
        }
    }

    async def handle_login(username_input: str, password_input: str) {
        auth_error = "";
        result = await login(username_input, password_input);
        if result.get("success", False) {
            user_id = result.get("user_id", "");
            username = result.get("username", "");
            auth_error = "";
            auth_username = "";
            auth_password = "";
            await load_notes();
        } else {
            auth_error = result.get("error", "");
        }
    }

    async def save_note_handler {
        editor_error = "";
        if not editor_title.strip() or not editor_text.strip() {
            editor_error = "Title and text are required";
            return;
        }

        result = {};
        if editing_note_id {
            result = await update_note(user_id, editing_note_id, editor_title, editor_text);
        } else {
            result = await add_note(user_id, editor_title, editor_text);
        }

        if result.get("success", False) {
            editor_title = "";
            editor_text = "";
            editing_note_id = "";
            show_editor = False;
            await load_notes();
        } else {
            editor_error = result.get("error", "");
        }
    }

    async def toggle_fav(note_id: str) {
        await toggle_favorite(user_id, note_id);
        await load_notes();
    }

    async def delete_note_handler(note_id: str) {
        await delete_note(user_id, note_id);
        await load_notes();
    }

    async def start_edit(note_id: str) {
        for note in notes {
            if note["note_id"] == note_id {
                editing_note_id = note_id;
                editor_title = note["title"];
                editor_text = note["text"];
                show_editor = True;
                break;
            }
        }
    }

    async def new_note_action {
        editing_note_id = "";
        editor_title = "";
        editor_text = "";
        editor_error = "";
        show_editor = True;
    }

    async def logout {
        user_id = "";
        username = "";
        notes = [];
        show_editor = False;
        auth_error = "";
        auth_username = "";
        auth_password = "";
        sign_up_mode = False;
    }

    if not user_id {
        return <div style={{"maxWidth": "400px", "margin": "50px auto", "fontFamily": "system-ui", "padding": "20px"}}>
            <h1>Notes App</h1>
            {auth_error and <div style={{"color": "red", "marginBottom": "10px", "padding": "10px", "backgroundColor": "#ffebee", "borderRadius": "4px"}}>{auth_error}</div>}
            <form onSubmit={lambda (e: FormEvent) {
                e.preventDefault();
                if sign_up_mode {
                    handle_signup(auth_username, auth_password);
                } else {
                    handle_login(auth_username, auth_password);
                }
            }} style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                <input
                    type="text"
                    placeholder="Username"
                    value={auth_username}
                    onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }}
                    style={{"padding": "10px", "fontSize": "16px", "borderRadius": "4px", "border": "1px solid #ddd"}}
                />
                <input
                    type="password"
                    placeholder="Password"
                    value={auth_password}
                    onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }}
                    style={{"padding": "10px", "fontSize": "16px", "borderRadius": "4px", "border": "1px solid #ddd"}}
                />
                <button type="submit" style={{"padding": "10px", "fontSize": "16px", "cursor": "pointer", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px"}}>
                    {sign_up_mode and <span>{"Sign Up"}</span>}
                    {not sign_up_mode and <span>{"Login"}</span>}
                </button>
                <button
                    type="button"
                    onClick={lambda { sign_up_mode = not sign_up_mode; }}
                    style={{"padding": "10px", "cursor": "pointer", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px"}}
                >
                    {sign_up_mode and <span>{"Already have an account? Login"}</span>}
                    {not sign_up_mode and <span>{"Don't have an account? Sign up"}</span>}
                </button>
            </form>
        </div>;
    } else {
        return <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px", "fontFamily": "system-ui"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px"}}>
                <h1>Notes</h1>
                <div>
                    <span style={{"marginRight": "15px"}}>Welcome, {username}</span>
                    <button onClick={logout} style={{"padding": "8px 16px", "cursor": "pointer", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px"}}>Logout</button>
                </div>
            </div>

            <button
                onClick={new_note_action}
                style={{"padding": "10px 20px", "marginBottom": "20px", "cursor": "pointer", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px"}}
            >
                + New Note
            </button>

            {show_editor and (
                <div style={{"position": "fixed", "top": "0", "left": "0", "right": "0", "bottom": "0", "backgroundColor": "rgba(0,0,0,0.5)", "display": "flex", "alignItems": "center", "justifyContent": "center", "zIndex": "1000"}}>
                    <div style={{"backgroundColor": "white", "padding": "30px", "borderRadius": "8px", "maxWidth": "600px", "width": "90%", "boxShadow": "0 4px 6px rgba(0,0,0,0.1)"}}>
                        {editing_note_id and <h2>{"Edit Note"}</h2>}
                        {not editing_note_id and <h2>{"New Note"}</h2>}
                        {editor_error and <div style={{"color": "red", "marginBottom": "10px"}}>{editor_error}</div>}
                        <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                            <input
                                type="text"
                                placeholder="Note title"
                                value={editor_title}
                                onChange={lambda (e: ChangeEvent) { editor_title = e.target.value; }}
                                style={{"padding": "10px", "fontSize": "16px", "borderRadius": "4px", "border": "1px solid #ddd"}}
                            />
                            <textarea
                                placeholder="Note text"
                                value={editor_text}
                                onChange={lambda (e: ChangeEvent) { editor_text = e.target.value; }}
                                style={{"padding": "10px", "fontSize": "16px", "minHeight": "200px", "borderRadius": "4px", "border": "1px solid #ddd", "fontFamily": "inherit"}}
                            />
                            <div style={{"display": "flex", "gap": "10px", "justifyContent": "flex-end"}}>
                                <button onClick={lambda {
                                    show_editor = False;
                                    editing_note_id = "";
                                    editor_title = "";
                                    editor_text = "";
                                    editor_error = "";
                                }} style={{"padding": "10px 20px", "cursor": "pointer", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px"}}>Cancel</button>
                                <button onClick={save_note_handler} style={{"padding": "10px 20px", "cursor": "pointer", "backgroundColor": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px"}}>Save</button>
                            </div>
                        </div>
                    </div>
                </div>
            )}

            <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "15px"}}>
                {[
                    <div key={note["note_id"]} style={{"border": "1px solid #ddd", "borderRadius": "8px", "padding": "15px", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                            <h3 style={{"margin": "0", "flex": "1"}}>{note["title"]}</h3>
                            <button
                                onClick={lambda { toggle_fav(note["note_id"]); }}
                                style={{"fontSize": "20px", "cursor": "pointer", "backgroundColor": "transparent", "border": "none", "padding": "0", "marginLeft": "10px"}}
                            >
                                {note["is_favorite"] and <span>{"*"}</span>}
                                {not note["is_favorite"] and <span>{"o"}</span>}
                            </button>
                        </div>
                        <p style={{"margin": "0 0 10px 0", "color": "#666", "whiteSpace": "pre-wrap"}}>{note["text"]}</p>
                        <div style={{"display": "flex", "gap": "10px"}}>
                            <button onClick={lambda { start_edit(note["note_id"]); }} style={{"flex": "1", "padding": "8px", "cursor": "pointer", "backgroundColor": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px"}}>Edit</button>
                            <button onClick={lambda { delete_note_handler(note["note_id"]); }} style={{"flex": "1", "padding": "8px", "cursor": "pointer", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px"}}>Delete</button>
                        </div>
                    </div>
                    for note in notes
                ]}
            </div>

            {len(notes) == 0 and not show_editor and (
                <div style={{"textAlign": "center", "color": "#999", "marginTop": "50px"}}>
                    <p>No notes yet. Click "New Note" to create one.</p>
                </div>
            )}
        </div>;
    }
}
