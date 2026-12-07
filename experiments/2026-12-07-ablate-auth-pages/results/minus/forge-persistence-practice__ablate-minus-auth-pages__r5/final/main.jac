import from store { User, Note, signup, login, add_note, get_notes, update_note, toggle_favorite, delete_note }

def:pub app -> JsxElement {
    has user_email: str = "",
        notes: list[Note] = [],
        new_title: str = "",
        new_text: str = "",
        edit_id: str = "",
        edit_title: str = "",
        edit_text: str = "",
        auth_error: str = "",
        add_error: str = "",
        email_input: str = "",
        password_input: str = "";

    can with entry { load_stored_user(); }

    def load_stored_user {
        stored = localStorage.getItem("user_email");
        if stored { user_email = stored; load_notes(); }
    }

    async def load_notes {
        notes = await get_notes(user_email);
    }

    async def handle_signup(e: FormEvent) {
        e.preventDefault();
        auth_error = "";
        email = email_input.strip();
        password = password_input.strip();
        if not email or not password {
            auth_error = "Email and password required";
            return;
        }
        result = await signup(email, password);
        if result {
            user_email = email;
            email_input = "";
            password_input = "";
            localStorage.setItem("user_email", user_email);
            await load_notes();
        } else {
            auth_error = "Sign up failed (email may exist)";
        }
    }

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        auth_error = "";
        email = email_input.strip();
        password = password_input.strip();
        if not email or not password {
            auth_error = "Email and password required";
            return;
        }
        result = await login(email, password);
        if result {
            user_email = email;
            email_input = "";
            password_input = "";
            localStorage.setItem("user_email", user_email);
            await load_notes();
        } else {
            auth_error = "Invalid email or password";
        }
    }

    def handle_logout {
        user_email = "";
        notes = [];
        new_title = "";
        new_text = "";
        edit_id = "";
        email_input = "";
        password_input = "";
        auth_error = "";
        localStorage.removeItem("user_email");
    }

    async def handle_add_note(e: FormEvent) {
        e.preventDefault();
        add_error = "";
        if not new_title.strip() or not new_text.strip() {
            add_error = "Title and text required";
            return;
        }
        result = await add_note(user_email, new_title, new_text);
        if result {
            new_title = "";
            new_text = "";
            await load_notes();
        } else {
            add_error = "Failed to add note";
        }
    }

    async def handle_edit_save(e: FormEvent) {
        e.preventDefault();
        if not edit_title.strip() or not edit_text.strip() {
            return;
        }
        result = await update_note(user_email, edit_id, edit_title, edit_text);
        if result {
            edit_id = "";
            await load_notes();
        }
    }

    def start_edit(note: Note) {
        edit_id = jid(note);
        edit_title = note.title;
        edit_text = note.text;
    }

    async def handle_toggle_favorite(note_id: str) {
        await toggle_favorite(user_email, note_id);
        await load_notes();
    }

    async def handle_delete(note_id: str) {
        await delete_note(user_email, note_id);
        await load_notes();
    }

    if not user_email {
        return <div style={{"maxWidth": "500px", "margin": "0 auto", "padding": "20px", "fontFamily": "sans-serif"}}>
            <h1>KeepNotes</h1>
            <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "20px"}}>
                <div style={{"border": "1px solid #ccc", "padding": "20px", "borderRadius": "8px"}}>
                    <h2>Sign Up</h2>
                    <form onSubmit={handle_signup}>
                        <div style={{"marginBottom": "10px"}}>
                            <input
                                type="email"
                                placeholder="Email"
                                value={email_input}
                                onChange={lambda (e: ChangeEvent) { email_input = e.target.value; }}
                                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
                            />
                        </div>
                        <div style={{"marginBottom": "10px"}}>
                            <input
                                type="password"
                                placeholder="Password"
                                value={password_input}
                                onChange={lambda (e: ChangeEvent) { password_input = e.target.value; }}
                                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
                            />
                        </div>
                        <button type="submit" style={{"width": "100%", "padding": "10px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                            Sign Up
                        </button>
                    </form>
                </div>
                <div style={{"border": "1px solid #ccc", "padding": "20px", "borderRadius": "8px"}}>
                    <h2>Log In</h2>
                    <form onSubmit={handle_login}>
                        <div style={{"marginBottom": "10px"}}>
                            <input
                                type="email"
                                placeholder="Email"
                                value={email_input}
                                onChange={lambda (e: ChangeEvent) { email_input = e.target.value; }}
                                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
                            />
                        </div>
                        <div style={{"marginBottom": "10px"}}>
                            <input
                                type="password"
                                placeholder="Password"
                                value={password_input}
                                onChange={lambda (e: ChangeEvent) { password_input = e.target.value; }}
                                style={{"width": "100%", "padding": "8px", "boxSizing": "border-box"}}
                            />
                        </div>
                        <button type="submit" style={{"width": "100%", "padding": "10px", "background": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                            Log In
                        </button>
                    </form>
                </div>
            </div>
            {auth_error and <p style={{"color": "red", "marginTop": "15px"}}>{auth_error}</p>}
        </div>;
    }

    return <div style={{"maxWidth": "1000px", "margin": "0 auto", "padding": "20px", "fontFamily": "sans-serif"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "30px"}}>
            <h1>KeepNotes - {user_email}</h1>
            <button onClick={handle_logout} style={{"padding": "8px 16px", "background": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                Log Out
            </button>
        </div>

        <div style={{"background": "#f5f5f5", "padding": "20px", "borderRadius": "8px", "marginBottom": "30px"}}>
            <h2>Add New Note</h2>
            <form onSubmit={handle_add_note}>
                <div style={{"marginBottom": "10px"}}>
                    <input
                        type="text"
                        placeholder="Note title"
                        value={new_title}
                        onChange={lambda (e: ChangeEvent) { new_title = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "4px"}}
                    />
                </div>
                <div style={{"marginBottom": "10px"}}>
                    <textarea
                        placeholder="Note text"
                        value={new_text}
                        onChange={lambda (e: ChangeEvent) { new_text = e.target.value; }}
                        style={{"width": "100%", "padding": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "4px", "minHeight": "100px", "fontFamily": "sans-serif"}}
                    />
                </div>
                <button type="submit" style={{"padding": "10px 20px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}>
                    Add Note
                </button>
            </form>
            {add_error and <p style={{"color": "red", "marginTop": "10px"}}>{add_error}</p>}
        </div>

        <div>
            <h2>Your Notes ({len(notes)})</h2>
            {len(notes) == 0 and <p style={{"color": "#666"}}>No notes yet. Create one above!</p>}
            <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(300px, 1fr))", "gap": "20px"}}>
                {[
                    <div key={jid(note)} style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "8px", "background": "white", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
                        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "10px"}}>
                            <h3 style={{"margin": "0", "flex": "1"}}>{note.title}</h3>
                            <button
                                onClick={lambda { handle_toggle_favorite(jid(note)); }}
                                style={{"background": "none", "border": "none", "fontSize": "20px", "cursor": "pointer", "padding": "0", "marginLeft": "10px"}}
                            >
                                {note.favorite and "⭐" or "☆"}
                            </button>
                        </div>
                        <p style={{"color": "#666", "margin": "0 0 15px 0", "whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>{note.text}</p>
                        <div style={{"display": "flex", "gap": "10px"}}>
                            <button
                                onClick={lambda { start_edit(note); }}
                                style={{"flex": "1", "padding": "8px", "background": "#2196F3", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}
                            >
                                Edit
                            </button>
                            <button
                                onClick={lambda { handle_delete(jid(note)); }}
                                style={{"flex": "1", "padding": "8px", "background": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px"}}
                            >
                                Delete
                            </button>
                        </div>
                    </div>
                    for note in notes
                ]}
            </div>
        </div>

        {edit_id and
            <div style={{"position": "fixed", "top": "0", "left": "0", "right": "0", "bottom": "0", "background": "rgba(0,0,0,0.5)", "display": "flex", "alignItems": "center", "justifyContent": "center", "zIndex": "1000"}}>
                <div style={{"background": "white", "padding": "30px", "borderRadius": "8px", "maxWidth": "500px", "width": "90%"}}>
                    <h2>Edit Note</h2>
                    <form onSubmit={handle_edit_save}>
                        <div style={{"marginBottom": "10px"}}>
                            <input
                                type="text"
                                placeholder="Note title"
                                value={edit_title}
                                onChange={lambda (e: ChangeEvent) { edit_title = e.target.value; }}
                                style={{"width": "100%", "padding": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "4px"}}
                            />
                        </div>
                        <div style={{"marginBottom": "15px"}}>
                            <textarea
                                placeholder="Note text"
                                value={edit_text}
                                onChange={lambda (e: ChangeEvent) { edit_text = e.target.value; }}
                                style={{"width": "100%", "padding": "10px", "boxSizing": "border-box", "border": "1px solid #ddd", "borderRadius": "4px", "minHeight": "150px", "fontFamily": "sans-serif"}}
                            />
                        </div>
                        <div style={{"display": "flex", "gap": "10px"}}>
                            <button type="submit" style={{"flex": "1", "padding": "10px", "background": "#4CAF50", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                                Save
                            </button>
                            <button
                                type="button"
                                onClick={lambda { edit_id = ""; }}
                                style={{"flex": "1", "padding": "10px", "background": "#666", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                            >
                                Cancel
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        }
    </div>;
}
