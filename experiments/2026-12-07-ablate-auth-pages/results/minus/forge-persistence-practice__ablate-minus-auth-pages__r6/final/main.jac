import from store { signup, login, get_user, add_note, list_notes, update_note, toggle_favorite, delete_note }

def render_note_card(n: dict[str, str], on_toggle_fav: Callable[[str], None], on_edit: Callable[[str, str, str], None], on_delete: Callable[[str], None]) -> JsxElement {
    is_fav = n["is_favorite"] == "True";
    bg_color: str;
    if is_fav { bg_color = "#fffacd"; } else { bg_color = "white"; }
    btn_color: str;
    if is_fav { btn_color = "#ffd700"; } else { btn_color = "#ddd"; }
    star: str;
    if is_fav { star = "★"; } else { star = "☆"; }

    <div key={n["id"]} style={{"padding": "16px", "border": "1px solid #ddd", "borderRadius": "4px", "backgroundColor": bg_color}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "start", "marginBottom": "8px"}}>
            <h3 style={{"margin": "0", "flex": "1"}}>{n["title"]}</h3>
            <button onClick={lambda { on_toggle_fav(n["id"]); }} style={{"padding": "6px 12px", "backgroundColor": btn_color}}>{star}</button>
        </div>
        <p style={{"margin": "0 0 12px 0", "whiteSpace": "pre-wrap"}}>{n["text"]}</p>
        <div style={{"display": "flex", "gap": "8px"}}>
            <button onClick={lambda { on_edit(n["id"], n["title"], n["text"]); }} style={{"flex": "1", "padding": "8px"}}>Edit</button>
            <button onClick={lambda { on_delete(n["id"]); }} style={{"flex": "1", "padding": "8px", "backgroundColor": "#ffcccc"}}>Delete</button>
        </div>
    </div>
}

def:pub app -> JsxElement {
    has user_id: str = "",
        user_name: str = "",
        is_auth: bool = False,
        view: str = "notes",
        notes: list[dict[str, str]] = [],
        auth_error: str = "",
        auth_username: str = "",
        auth_password: str = "",
        note_title: str = "",
        note_text: str = "",
        edit_id: str = "",
        edit_title: str = "",
        edit_text: str = "";

    async def handle_signup(e: FormEvent) {
        e.preventDefault();
        auth_error = "";
        if not auth_username.strip() or not auth_password.strip() { auth_error = "Required"; return; }
        u = await signup(auth_username, auth_password);
        if u is None { auth_error = "User exists"; return; }
        user_id = jid(u);
        user_name = u.username;
        is_auth = True;
        auth_username = "";
        auth_password = "";
        view = "notes";
        await load_notes();
    }

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        auth_error = "";
        if not auth_username.strip() or not auth_password.strip() { auth_error = "Required"; return; }
        u = await login(auth_username, auth_password);
        if u is None { auth_error = "Invalid"; return; }
        user_id = jid(u);
        user_name = u.username;
        is_auth = True;
        auth_username = "";
        auth_password = "";
        view = "notes";
        await load_notes();
    }

    def handle_logout {
        is_auth = False;
        user_id = "";
        user_name = "";
        notes = [];
        auth_username = "";
        auth_password = "";
        note_title = "";
        note_text = "";
        edit_id = "";
        view = "notes";
    }

    async def load_notes {
        notes = await list_notes(user_id);
    }

    async def handle_add_note(e: FormEvent) {
        e.preventDefault();
        if not note_title.strip() or not note_text.strip() { return; }
        result = await add_note(user_id, note_title, note_text);
        if result { note_title = ""; note_text = ""; await load_notes(); }
    }

    async def start_edit(n_id: str, t: str, txt: str) {
        edit_id = n_id;
        edit_title = t;
        edit_text = txt;
        view = "edit";
    }

    async def handle_edit_note(e: FormEvent) {
        e.preventDefault();
        if not edit_title.strip() or not edit_text.strip() { return; }
        success = await update_note(user_id, edit_id, edit_title, edit_text);
        if success { edit_id = ""; edit_title = ""; edit_text = ""; view = "notes"; await load_notes(); }
    }

    async def handle_toggle_fav(n_id: str) {
        await toggle_favorite(user_id, n_id);
        await load_notes();
    }

    async def handle_delete(n_id: str) {
        await delete_note(user_id, n_id);
        await load_notes();
    }

    <div style={{"fontFamily": "system-ui", "maxWidth": "900px", "margin": "0 auto"}}>
        {<div style={{"maxWidth": "400px", "margin": "50px auto"}}>
            <h1>Keep Notes</h1>
            {<div>
                <h2>Sign Up</h2>
                <form onSubmit={handle_signup}>
                    <input type="text" placeholder="Username" value={auth_username} onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }} style={{"width": "100%", "padding": "8px", "marginBottom": "12px", "boxSizing": "border-box"}} />
                    <input type="password" placeholder="Password" value={auth_password} onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }} style={{"width": "100%", "padding": "8px", "marginBottom": "12px", "boxSizing": "border-box"}} />
                    {auth_error and <p style={{"color": "red"}}>{auth_error}</p>}
                    <button type="submit" style={{"width": "100%", "padding": "10px", "marginBottom": "12px"}}>Sign Up</button>
                </form>
                <button onClick={lambda { view = "login"; auth_error = ""; }} style={{"width": "100%", "padding": "10px"}}>Already have account? Login</button>
            </div> if view == "signup" else
            <div>
                <h2>Login</h2>
                <form onSubmit={handle_login}>
                    <input type="text" placeholder="Username" value={auth_username} onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }} style={{"width": "100%", "padding": "8px", "marginBottom": "12px", "boxSizing": "border-box"}} />
                    <input type="password" placeholder="Password" value={auth_password} onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }} style={{"width": "100%", "padding": "8px", "marginBottom": "12px", "boxSizing": "border-box"}} />
                    {auth_error and <p style={{"color": "red"}}>{auth_error}</p>}
                    <button type="submit" style={{"width": "100%", "padding": "10px", "marginBottom": "12px"}}>Login</button>
                </form>
                <button onClick={lambda { view = "signup"; auth_error = ""; }} style={{"width": "100%", "padding": "10px"}}>No account? Sign Up</button>
            </div>
            }
        </div> if not is_auth else
        <div style={{"maxWidth": "600px", "margin": "20px auto"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "20px"}}>
                <h1>Keep Notes</h1>
                <div style={{"textAlign": "right"}}>
                    <p style={{"margin": "0 0 8px 0"}}>Logged in as: <strong>{user_name}</strong></p>
                    <button onClick={handle_logout} style={{"padding": "8px 12px"}}>Logout</button>
                </div>
            </div>

            {<div>
                <h1>Edit Note</h1>
                <form onSubmit={handle_edit_note}>
                    <input type="text" placeholder="Title" value={edit_title} onChange={lambda (e: ChangeEvent) { edit_title = e.target.value; }} style={{"width": "100%", "padding": "8px", "marginBottom": "12px", "boxSizing": "border-box", "fontSize": "16px"}} />
                    <textarea placeholder="Note text" value={edit_text} onChange={lambda (e: ChangeEvent) { edit_text = e.target.value; }} style={{"width": "100%", "padding": "8px", "marginBottom": "12px", "boxSizing": "border-box", "minHeight": "200px", "fontSize": "14px"}} />
                    <div style={{"display": "flex", "gap": "8px"}}>
                        <button type="submit" style={{"flex": "1", "padding": "10px"}}>Save</button>
                        <button type="button" onClick={lambda { view = "notes"; }} style={{"flex": "1", "padding": "10px"}}>Cancel</button>
                    </div>
                </form>
            </div> if view == "edit" else
            <div>
                <form onSubmit={handle_add_note} style={{"marginBottom": "30px", "padding": "16px", "border": "1px solid #ccc", "borderRadius": "4px"}}>
                    <h2 style={{"marginTop": "0"}}>Add New Note</h2>
                    <input type="text" placeholder="Title" value={note_title} onChange={lambda (e: ChangeEvent) { note_title = e.target.value; }} style={{"width": "100%", "padding": "8px", "marginBottom": "12px", "boxSizing": "border-box"}} />
                    <textarea placeholder="Note text" value={note_text} onChange={lambda (e: ChangeEvent) { note_text = e.target.value; }} style={{"width": "100%", "padding": "8px", "marginBottom": "12px", "boxSizing": "border-box", "minHeight": "120px"}} />
                    <button type="submit" style={{"padding": "10px 16px", "fontSize": "16px"}}>Add Note</button>
                </form>

                <h2>Your Notes ({len(notes)})</h2>
                {<p style={{"color": "#666"}}>No notes yet!</p> if len(notes) == 0 else
                <div style={{"display": "grid", "gap": "12px"}}>
                    {[
                        render_note_card(n, handle_toggle_fav, start_edit, handle_delete)
                        for n in notes
                    ]}
                </div>
                }
            </div>
            }
        </div>
        }
    </div>
}
