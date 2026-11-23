import from store { User, Note, signup, login, get_user_notes, add_note, update_note, delete_note, toggle_favorite }

def:pub app -> JsxElement {
    has current_user: User | None = None,
        notes: list[Note] = [],
        current_page: str = "login",
        signup_username: str = "",
        signup_password: str = "",
        signup_error: str = "",
        login_username: str = "",
        login_password: str = "",
        login_error: str = "",
        note_title: str = "",
        note_text: str = "",
        editing_id: str | None = None,
        edit_title: str = "",
        edit_text: str = "";

    can with entry { }

    async def load_notes {
        if current_user is not None {
            notes = await get_user_notes(current_user);
        }
    }

    async def handle_signup(e: FormEvent) {
        e.preventDefault();
        result = await signup(signup_username, signup_password);
        if result {
            signup_error = "";
            signup_username = "";
            signup_password = "";
            current_page = "login";
        } else {
            signup_error = "Username already exists or invalid input";
        }
    }

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        user = await login(login_username, login_password);
        if user is not None {
            current_user = user;
            login_error = "";
            login_username = "";
            login_password = "";
            await load_notes();
            current_page = "notes";
        } else {
            login_error = "Invalid username or password";
        }
    }

    async def add_note_handler(e: FormEvent) {
        e.preventDefault();
        if current_user is not None {
            new_note = await add_note(current_user, note_title, note_text);
            if new_note is not None {
                note_title = "";
                note_text = "";
                await load_notes();
            }
        }
    }

    async def update_note_handler(e: FormEvent) {
        e.preventDefault();
        if editing_id is not None {
            for n in notes {
                if jid(n) == editing_id {
                    result = await update_note(n, edit_title, edit_text);
                    if result {
                        editing_id = None;
                        edit_title = "";
                        edit_text = "";
                        await load_notes();
                    }
                    break;
                }
            }
        }
    }

    async def delete_note_handler(note_id: str) {
        for n in notes {
            if jid(n) == note_id {
                await delete_note(n);
                await load_notes();
                break;
            }
        }
    }

    async def toggle_fav(note_id: str) {
        for n in notes {
            if jid(n) == note_id {
                await toggle_favorite(n);
                await load_notes();
                break;
            }
        }
    }

    async def logout_handler {
        current_user = None;
        notes = [];
        current_page = "login";
        note_title = "";
        note_text = "";
        editing_id = None;
    }

    <div>
        {current_page == "login" and
            <div class="container auth-container">
                <div class="auth-box">
                    <h1>Keep Notes</h1>
                    <form onSubmit={handle_login}>
                        <div class="form-group">
                            <input placeholder="Username" value={login_username}
                                onChange={lambda (e: ChangeEvent) { login_username = e.target.value; }}/>
                        </div>
                        <div class="form-group">
                            <input type="password" placeholder="Password" value={login_password}
                                onChange={lambda (e: ChangeEvent) { login_password = e.target.value; }}/>
                        </div>
                        <button type="submit" class="btn-primary">Log In</button>
                        <button type="button" class="btn-secondary" onClick={lambda { current_page = "signup"; }}>Create Account</button>
                    </form>
                    {login_error and <p class="error-message">{login_error}</p>}
                </div>
            </div>
        }
        {current_page == "signup" and
            <div class="container auth-container">
                <div class="auth-box">
                    <h1>Keep Notes</h1>
                    <h2>Sign Up</h2>
                    <form onSubmit={handle_signup}>
                        <div class="form-group">
                            <input placeholder="Username" value={signup_username}
                                onChange={lambda (e: ChangeEvent) { signup_username = e.target.value; }}/>
                        </div>
                        <div class="form-group">
                            <input type="password" placeholder="Password" value={signup_password}
                                onChange={lambda (e: ChangeEvent) { signup_password = e.target.value; }}/>
                        </div>
                        <button type="submit" class="btn-primary">Sign Up</button>
                        <button type="button" class="btn-secondary" onClick={lambda { current_page = "login"; }}>Back to Login</button>
                    </form>
                    {signup_error and <p class="error-message">{signup_error}</p>}
                </div>
            </div>
        }
        {current_page == "notes" and
            <div class="container">
                <div class="header">
                    <h1>Keep Notes</h1>
                    <button onClick={logout_handler} class="btn-logout">Log Out</button>
                </div>
                <p class="welcome-msg">Welcome, {current_user.username if current_user is not None else ""}!</p>

                {editing_id is None and
                    <form onSubmit={add_note_handler} class="add-note-form">
                        <h2>Add New Note</h2>
                        <div class="form-group">
                            <input placeholder="Note Title" value={note_title}
                                onChange={lambda (e: ChangeEvent) { note_title = e.target.value; }}/>
                        </div>
                        <div class="form-group">
                            <textarea placeholder="Note Text" value={note_text}
                                onChange={lambda (e: ChangeEvent) { note_text = e.target.value; }}/>
                        </div>
                        <button type="submit" class="btn-primary">Add Note</button>
                    </form>
                }

                {editing_id is not None and
                    <form onSubmit={update_note_handler} class="edit-note-form">
                        <h2>Edit Note</h2>
                        <div class="form-group">
                            <input placeholder="Note Title" value={edit_title}
                                onChange={lambda (e: ChangeEvent) { edit_title = e.target.value; }}/>
                        </div>
                        <div class="form-group">
                            <textarea placeholder="Note Text" value={edit_text}
                                onChange={lambda (e: ChangeEvent) { edit_text = e.target.value; }}/>
                        </div>
                        <button type="submit" class="btn-primary">Update Note</button>
                        <button type="button" class="btn-secondary" onClick={lambda { editing_id = None; }}>Cancel</button>
                    </form>
                }

                <div class="notes-list">
                    {notes and len(notes) > 0 and
                        [
                            <div key={jid(n)} class={"note-card " + ("favorite" if n.is_favorite else "")}>
                                <div class="note-header">
                                    <h3>{n.title}</h3>
                                    <button class="btn-favorite" onClick={lambda { toggle_fav(jid(n)); }} title={"Remove from favorites" if n.is_favorite else "Add to favorites"}>
                                        {"★" if n.is_favorite else "☆"}
                                    </button>
                                </div>
                                <p class="note-text">{n.text}</p>
                                <div class="note-actions">
                                    <button class="btn-edit" onClick={lambda { editing_id = jid(n); edit_title = n.title; edit_text = n.text; }}>Edit</button>
                                    <button class="btn-delete" onClick={lambda { delete_note_handler(jid(n)); }}>Delete</button>
                                </div>
                            </div>
                            for n in notes
                        ]
                    }
                    {not notes or len(notes) == 0 and
                        <p class="no-notes">No notes yet. Create one to get started!</p>
                    }
                </div>
            </div>
        }
        <style>{"""
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }

        .container {
            max-width: 900px;
            margin: 0 auto;
        }

        .auth-container {
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
        }

        .auth-box {
            background: white;
            border-radius: 12px;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.3);
            padding: 40px;
            width: 100%;
            max-width: 400px;
        }

        .auth-box h1 {
            color: #667eea;
            margin-bottom: 10px;
            text-align: center;
        }

        .auth-box h2 {
            color: #666;
            font-size: 18px;
            margin-bottom: 25px;
            text-align: center;
        }

        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            background: white;
            padding: 20px;
            border-radius: 12px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }

        .header h1 {
            color: #667eea;
            margin: 0;
        }

        .welcome-msg {
            color: white;
            margin-bottom: 20px;
            font-size: 16px;
        }

        .form-group {
            margin-bottom: 15px;
        }

        input, textarea {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 6px;
            font-size: 14px;
            font-family: inherit;
            transition: border-color 0.3s;
        }

        input:focus, textarea:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
        }

        textarea {
            min-height: 100px;
            resize: vertical;
        }

        button {
            padding: 12px 24px;
            border: none;
            border-radius: 6px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
        }

        .btn-primary {
            background: #667eea;
            color: white;
            width: 100%;
            margin-bottom: 10px;
        }

        .btn-primary:hover {
            background: #5568d3;
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(102, 126, 234, 0.4);
        }

        .btn-secondary {
            background: #f0f0f0;
            color: #333;
            width: 100%;
            margin-bottom: 10px;
        }

        .btn-secondary:hover {
            background: #e0e0e0;
        }

        .btn-logout {
            background: #ff6b6b;
            color: white;
        }

        .btn-logout:hover {
            background: #ee5a52;
        }

        .error-message {
            color: #ff6b6b;
            font-size: 14px;
            margin-top: 10px;
            text-align: center;
        }

        .add-note-form, .edit-note-form {
            background: white;
            padding: 25px;
            border-radius: 12px;
            margin-bottom: 30px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }

        .add-note-form h2, .edit-note-form h2 {
            color: #667eea;
            font-size: 20px;
            margin-bottom: 20px;
        }

        .add-note-form button, .edit-note-form button {
            margin-right: 10px;
        }

        .notes-list {
            display: grid;
            gap: 20px;
        }

        .note-card {
            background: white;
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
            transition: all 0.3s;
        }

        .note-card:hover {
            box-shadow: 0 8px 24px rgba(0, 0, 0, 0.15);
            transform: translateY(-2px);
        }

        .note-card.favorite {
            border-left: 4px solid #ffd700;
            background: linear-gradient(135deg, white 0%, rgba(255, 215, 0, 0.05) 100%);
        }

        .note-header {
            display: flex;
            justify-content: space-between;
            align-items: start;
            margin-bottom: 12px;
            gap: 10px;
        }

        .note-header h3 {
            color: #667eea;
            margin: 0;
            font-size: 18px;
            flex: 1;
        }

        .btn-favorite {
            background: none;
            border: none;
            font-size: 24px;
            cursor: pointer;
            padding: 0;
            color: #ffd700;
            transition: transform 0.2s;
        }

        .btn-favorite:hover {
            transform: scale(1.2);
        }

        .note-text {
            color: #555;
            line-height: 1.6;
            margin-bottom: 15px;
            white-space: pre-wrap;
            word-break: break-word;
        }

        .note-actions {
            display: flex;
            gap: 8px;
        }

        .btn-edit, .btn-delete {
            flex: 1;
            padding: 10px 15px;
            font-size: 13px;
        }

        .btn-edit {
            background: #667eea;
            color: white;
        }

        .btn-edit:hover {
            background: #5568d3;
        }

        .btn-delete {
            background: #ff6b6b;
            color: white;
        }

        .btn-delete:hover {
            background: #ee5a52;
        }

        .no-notes {
            text-align: center;
            color: white;
            font-size: 16px;
            padding: 40px;
        }

        @media (max-width: 600px) {
            .container {
                padding: 0;
            }

            .auth-box {
                padding: 25px;
            }

            .header {
                flex-direction: column;
                gap: 15px;
                text-align: center;
            }

            .note-header {
                flex-direction: column;
            }

            .note-actions {
                width: 100%;
            }

            .btn-edit, .btn-delete {
                width: 100%;
            }
        }
    """}</style>
    </div>
}
