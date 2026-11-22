import from components.notes_list { NotesList }
import from components.note_detail { NoteDetail }
import from store {
    login,
    signup,
    get_current_user,
    logout,
    get_user_notes,
    get_note,
    get_related_notes,
    add_note,
    update_note,
    delete_note,
    link_notes,
    summarize_note,
    answer_question
}
import from models { Note }

def:pub app -> JsxElement {
    has user_logged_in: bool = False,
        auth_mode: str = "login",
        auth_username: str = "",
        auth_password: str = "",
        auth_error: str = "",
        auth_loading: bool = False,
        notes: list[Note] = [],
        selected_note: Note | None = None,
        related_notes: list[Note] = [],
        summary: str = "",
        answer: str = "",
        is_loading: bool = False;

    can with entry { load_initial(); }

    async def load_initial {
        user = await get_current_user();
        if user is not None {
            user_logged_in = True;
            await load_notes();
        }
    }

    async def load_notes {
        notes = await get_user_notes();
        selected_note = None;
        related_notes = [];
        summary = "";
        answer = "";
    }

    async def handle_logout {
        await logout();
        user_logged_in = False;
        notes = [];
        selected_note = None;
        related_notes = [];
        summary = "";
        answer = "";
    }

    async def handle_select_note(note_id: str) {
        is_loading = True;
        selected_note = await get_note(note_id);
        related_notes = await get_related_notes(note_id);
        summary = "";
        answer = "";
        is_loading = False;
    }

    async def handle_new_note {
        selected_note = None;
        related_notes = [];
        summary = "";
        answer = "";
    }

    async def handle_save_note(note_id: str, title: str) {
        is_loading = True;
        if note_id == "" {
            note = await add_note(title, "");
            if note is not None {
                await load_notes();
            }
        } else {
            await update_note(note_id, title, "");
        }
        is_loading = False;
    }

    async def handle_delete_note(note_id: str) {
        is_loading = True;
        await delete_note(note_id);
        await load_notes();
        is_loading = False;
    }

    async def handle_link_notes(from_id: str, to_id: str, desc: str) {
        is_loading = True;
        success = await link_notes(from_id, to_id, desc);
        if success {
            related_notes = await get_related_notes(from_id);
        }
        is_loading = False;
    }

    async def handle_summarize(note_id: str) {
        is_loading = True;
        if selected_note is not None {
            summary = await summarize_note(selected_note.content);
        }
        is_loading = False;
    }

    async def handle_ask_ai(question: str) {
        is_loading = True;
        if selected_note is not None {
            answer = await answer_question(selected_note.content, question);
        }
        is_loading = False;
    }

    async def handle_auth_login(e: FormEvent) {
        e.preventDefault();
        auth_loading = True;
        auth_error = "";
        success = await login(auth_username, auth_password);
        auth_loading = False;
        if not success {
            auth_error = "Invalid username or password";
            return;
        }
        user_logged_in = True;
        auth_username = "";
        auth_password = "";
        await load_notes();
    }

    async def handle_auth_signup(e: FormEvent) {
        e.preventDefault();
        auth_loading = True;
        auth_error = "";
        success = await signup(auth_username, auth_password);
        auth_loading = False;
        if not success {
            auth_error = "Username taken or invalid input";
            return;
        }
        success = await login(auth_username, auth_password);
        auth_loading = False;
        if not success {
            auth_error = "Signup succeeded but login failed";
            return;
        }
        user_logged_in = True;
        auth_username = "";
        auth_password = "";
        auth_mode = "login";
        await load_notes();
    }

    <div class="app-container">
        {not user_logged_in and <div class="auth-container">
            <h1>LinkedNotes</h1>
            {auth_mode == "login" and <form onSubmit={handle_auth_login}>
                <h2>Login</h2>
                <input
                    type="text"
                    placeholder="Username"
                    value={auth_username}
                    onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }}
                />
                <input
                    type="password"
                    placeholder="Password"
                    value={auth_password}
                    onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }}
                />
                <button type="submit" disabled={auth_loading}>Login</button>
                <button type="button" onClick={lambda { auth_mode = "signup"; auth_error = ""; }}>Sign Up</button>
                {auth_error and <p class="error">{auth_error}</p>}
            </form>}
            {auth_mode == "signup" and <form onSubmit={handle_auth_signup}>
                <h2>Sign Up</h2>
                <input
                    type="text"
                    placeholder="Username"
                    value={auth_username}
                    onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }}
                />
                <input
                    type="password"
                    placeholder="Password"
                    value={auth_password}
                    onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }}
                />
                <button type="submit" disabled={auth_loading}>Sign Up</button>
                <button type="button" onClick={lambda { auth_mode = "login"; auth_error = ""; }}>Back to Login</button>
                {auth_error and <p class="error">{auth_error}</p>}
            </form>}
        </div>}
        {user_logged_in and <div class="app-main">
            <div class="app-header">
                <h1>LinkedNotes</h1>
                <button onClick={lambda { handle_logout(); }}>Logout</button>
            </div>
            <div class="app-content">
                <NotesList
                    notes={notes}
                    on_select={handle_select_note}
                    on_new={handle_new_note}
                    on_delete={handle_delete_note}
                />
                <NoteDetail
                    note={selected_note}
                    related={related_notes}
                    on_back={handle_new_note}
                    on_save={handle_save_note}
                    on_link={handle_link_notes}
                    on_summarize={handle_summarize}
                    on_ask={handle_ask_ai}
                    summary={summary}
                    answer={answer}
                    is_loading={is_loading}
                />
            </div>
        </div>}

        <style>{"""
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; background: #f5f5f5; }

            .app-container { min-height: 100vh; }

            .auth-container {
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                min-height: 100vh;
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                color: white;
            }

            .auth-container h1 { font-size: 2.5em; margin-bottom: 2em; }
            .auth-container form {
                background: white;
                color: #333;
                padding: 2em;
                border-radius: 8px;
                box-shadow: 0 4px 6px rgba(0,0,0,0.1);
                width: 100%;
                max-width: 300px;
            }

            .auth-container h2 { margin-bottom: 1em; }
            .auth-container input {
                width: 100%;
                padding: 0.8em;
                margin-bottom: 1em;
                border: 1px solid #ddd;
                border-radius: 4px;
                font-size: 1em;
            }

            .auth-container button {
                width: 100%;
                padding: 0.8em;
                margin-bottom: 0.5em;
                background: #667eea;
                color: white;
                border: none;
                border-radius: 4px;
                cursor: pointer;
                font-size: 1em;
            }

            .auth-container button:hover { background: #764ba2; }
            .auth-container button:disabled { background: #ccc; cursor: not-allowed; }
            .error { color: #d32f2f; margin-top: 1em; }

            .app-main { display: flex; flex-direction: column; min-height: 100vh; }
            .app-header {
                background: #667eea;
                color: white;
                padding: 1.5em;
                display: flex;
                justify-content: space-between;
                align-items: center;
                box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            }

            .app-header button {
                background: white;
                color: #667eea;
                padding: 0.5em 1em;
                border: none;
                border-radius: 4px;
                cursor: pointer;
            }

            .app-content {
                display: flex;
                flex: 1;
                gap: 2em;
                padding: 2em;
                max-width: 1200px;
                margin: 0 auto;
                width: 100%;
            }

            .notes-list {
                flex: 0 0 300px;
                background: white;
                border-radius: 8px;
                padding: 1.5em;
                box-shadow: 0 2px 4px rgba(0,0,0,0.1);
                height: fit-content;
            }

            .list-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 1em;
            }

            .list-header button {
                background: #667eea;
                color: white;
                border: none;
                padding: 0.5em 1em;
                border-radius: 4px;
                cursor: pointer;
            }

            .notes-list ul { list-style: none; }
            .notes-list li {
                padding: 1em;
                margin-bottom: 0.5em;
                background: #f9f9f9;
                border-radius: 4px;
                cursor: pointer;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            .notes-list li:hover { background: #f0f0f0; }
            .note-item { flex: 1; }
            .note-item h3 { font-size: 0.95em; margin-bottom: 0.3em; }
            .note-item p { font-size: 0.85em; color: #666; }
            .notes-list button { background: #d32f2f; color: white; border: none; padding: 0.3em 0.6em; border-radius: 3px; cursor: pointer; }
            .empty { color: #999; text-align: center; padding: 2em 0; }

            .note-detail {
                flex: 1;
                background: white;
                border-radius: 8px;
                padding: 1.5em;
                box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            }

            .detail-header {
                display: flex;
                align-items: center;
                gap: 1em;
                margin-bottom: 1.5em;
            }

            .detail-header button {
                background: #667eea;
                color: white;
                border: none;
                padding: 0.5em 1em;
                border-radius: 4px;
                cursor: pointer;
            }

            .detail-header h2 { flex: 1; }

            .note-editor {
                margin-bottom: 1.5em;
            }

            .note-editor input {
                width: 100%;
                padding: 0.8em;
                margin-bottom: 0.5em;
                border: 1px solid #ddd;
                border-radius: 4px;
                font-size: 1em;
            }

            .note-editor textarea {
                width: 100%;
                min-height: 200px;
                padding: 0.8em;
                margin-bottom: 0.5em;
                border: 1px solid #ddd;
                border-radius: 4px;
                font-size: 1em;
                font-family: inherit;
            }

            .note-editor button {
                background: #4caf50;
                color: white;
                border: none;
                padding: 0.8em 1.5em;
                border-radius: 4px;
                cursor: pointer;
            }

            .note-editor button:hover { background: #45a049; }

            .ai-features {
                background: #f9f9f9;
                padding: 1.5em;
                border-radius: 4px;
                margin-bottom: 1.5em;
            }

            .ai-features h3 { margin-bottom: 1em; }
            .summarize { margin-bottom: 1.5em; }
            .summarize button { background: #2196f3; color: white; border: none; padding: 0.5em 1em; border-radius: 4px; cursor: pointer; }
            .summarize p { margin-top: 0.8em; padding: 1em; background: white; border-radius: 4px; border-left: 4px solid #2196f3; }

            .ask-ai div { display: flex; gap: 0.5em; margin-bottom: 0.8em; }
            .ask-ai input { flex: 1; padding: 0.6em; border: 1px solid #ddd; border-radius: 4px; }
            .ask-ai button { background: #2196f3; color: white; border: none; padding: 0.6em 1em; border-radius: 4px; cursor: pointer; }
            .ask-ai p { margin-top: 0.8em; padding: 1em; background: white; border-radius: 4px; border-left: 4px solid #2196f3; }

            .related-notes { margin-bottom: 1.5em; }
            .related-notes ul { list-style: none; }
            .related-notes li { padding: 1em; background: #f9f9f9; border-radius: 4px; margin-bottom: 0.5em; }
            .related-notes strong { display: block; margin-bottom: 0.3em; }
            .related-notes p { font-size: 0.9em; color: #666; }

            .link-notes { background: #f9f9f9; padding: 1.5em; border-radius: 4px; }
            .link-notes div { display: flex; gap: 0.5em; }
            .link-notes input { flex: 1; padding: 0.6em; border: 1px solid #ddd; border-radius: 4px; }
            .link-notes button { background: #ff9800; color: white; border: none; padding: 0.6em 1em; border-radius: 4px; cursor: pointer; }

            @media (max-width: 768px) {
                .app-content { flex-direction: column; }
                .notes-list { flex: unset; }
            }
        """}</style>
    </div>
}
