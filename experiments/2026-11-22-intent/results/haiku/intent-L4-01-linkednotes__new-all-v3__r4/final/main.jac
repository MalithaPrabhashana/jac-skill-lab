import from store { Note }
import from auth { signup, login, get_current_user, SignupResponse, LoginResponse }
import from notes {
    create_note_handler, list_notes_handler, get_note_handler,
    update_note_handler, delete_note_handler, link_notes_handler,
    unlink_notes_handler, get_related_notes_handler, NoteData,
    CreateNoteRequest, UpdateNoteRequest, LinkNoteRequest
}
import from ai { summarize_note, answer_question }

def:pub app -> JsxElement {
    has auth_token: str = "",
        current_user: str = "",
        page: str = "login",
        error_msg: str = "",
        success_msg: str = "";

    async def handle_login(username: str, password: str) {
        result: LoginResponse = await login(username, password);
        if result.success {
            auth_token = result.token or "";
            current_user = result.user_id or "";
            page = "notes";
            success_msg = "Logged in successfully!";
            error_msg = "";
        } else {
            error_msg = result.message;
        }
    }

    async def handle_signup(username: str, email: str, password: str) {
        result: SignupResponse = await signup(username, email, password);
        if result.success {
            page = "login";
            success_msg = "Account created! Please log in.";
            error_msg = "";
        } else {
            error_msg = result.message;
        }
    }

    async def handle_logout() {
        auth_token = "";
        current_user = "";
        page = "login";
        success_msg = "Logged out successfully!";
    }

    if page == "login" {
        return <LoginPage on_login={handle_login} on_signup={lambda { page = "signup"; }}
            error={error_msg} success={success_msg}/>;
    } elif page == "signup" {
        return <SignupPage on_signup={handle_signup} on_back={lambda { page = "login"; }}
            error={error_msg} success={success_msg}/>;
    } elif page == "notes" and current_user {
        return <NotesPage user_id={current_user} auth_token={auth_token}
            on_logout={handle_logout}/>;
    }
    return <div>Loading...</div>;
}

def LoginPage(on_login: Callable[[str, str], None],
              on_signup: Callable[[], None],
              error: str,
              success: str) -> JsxElement {
    has username: str = "",
        password: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        await on_login(username, password);
        username = "";
        password = "";
    }

    return <div class="auth-container">
        <div class="auth-box">
            <h1>Linked Notes</h1>
            {success and <div class="success">{success}</div>}
            {error and <div class="error">{error}</div>}
            <form onSubmit={submit}>
                <input type="text" placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <input type="password" placeholder="Password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
                <button type="submit">Login</button>
            </form>
            <p>Don't have an account? <button class="link-btn" onClick={on_signup}>Sign up</button></p>
        </div>
    </div>;
}

def SignupPage(on_signup: Callable[[str, str, str], None],
               on_back: Callable[[], None],
               error: str,
               success: str) -> JsxElement {
    has username: str = "",
        email: str = "",
        password: str = "";

    async def submit(e: FormEvent) {
        e.preventDefault();
        await on_signup(username, email, password);
        username = "";
        email = "";
        password = "";
    }

    return <div class="auth-container">
        <div class="auth-box">
            <h1>Create Account</h1>
            {success and <div class="success">{success}</div>}
            {error and <div class="error">{error}</div>}
            <form onSubmit={submit}>
                <input type="text" placeholder="Username" value={username}
                    onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
                <input type="email" placeholder="Email" value={email}
                    onChange={lambda (e: ChangeEvent) { email = e.target.value; }}/>
                <input type="password" placeholder="Password" value={password}
                    onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
                <button type="submit">Sign Up</button>
            </form>
            <p><button class="link-btn" onClick={on_back}>Back to login</button></p>
        </div>
    </div>;
}

def NotesPage(user_id: str, auth_token: str, on_logout: Callable[[], None]) -> JsxElement {
    has notes: list[NoteData] = [],
        current_note: NoteData | None = None,
        related_notes: list[NoteData] = [],
        view: str = "list",
        new_note_title: str = "",
        new_note_content: str = "",
        summary: str = "",
        loading_summary: bool = False,
        ai_question: str = "",
        ai_answer: str = "",
        loading_answer: bool = False,
        linking_to: str = "",
        error_msg: str = "",
        note_previews: dict[str, str] = {};

    can with entry {
        load_notes();
    }

    async def load_notes {
        notes = await list_notes_handler(user_id);
    }

    async def create_new_note(e: FormEvent) {
        e.preventDefault();
        if not new_note_title or not new_note_content {
            error_msg = "Please fill in all fields";
            return;
        }
        req = CreateNoteRequest(title=new_note_title, content=new_note_content);
        result = await create_note_handler(user_id, req);
        if result {
            new_note_title = "";
            new_note_content = "";
            error_msg = "";
            await load_notes();
            view = "list";
        } else {
            error_msg = "Failed to create note";
        }
    }

    async def view_note(note: NoteData) {
        current_note = note;
        related_notes = await get_related_notes_handler(note.id);
        summary = "";
        ai_answer = "";
        view = "detail";
    }

    async def delete_current_note() {
        if current_note {
            if await delete_note_handler(current_note.id) {
                await load_notes();
                current_note = None;
                view = "list";
            } else {
                error_msg = "Failed to delete note";
            }
        }
    }

    async def get_summary() {
        if current_note {
            loading_summary = True;
            summary = await summarize_note(current_note.id);
            loading_summary = False;
        }
    }

    async def ask_ai(e: FormEvent) {
        e.preventDefault();
        if not ai_question {
            return;
        }
        loading_answer = True;
        ai_answer = await answer_question(user_id, ai_question);
        loading_answer = False;
    }

    async def link_note_handler(e: FormEvent) {
        e.preventDefault();
        if current_note and linking_to {
            if await link_notes_handler(current_note.id, linking_to) {
                related_notes = await get_related_notes_handler(current_note.id);
                linking_to = "";
            } else {
                error_msg = "Failed to link notes";
            }
        }
    }

    return <div class="notes-container">
        <header class="notes-header">
            <h1>Linked Notes</h1>
            <button class="logout-btn" onClick={on_logout}>Logout</button>
        </header>

        {error_msg and <div class="error">{error_msg}</div>}

        {view == "list" and <div class="notes-list-view">
            <div class="create-section">
                <h2>Create New Note</h2>
                <form onSubmit={create_new_note}>
                    <input type="text" placeholder="Title" value={new_note_title}
                        onChange={lambda (e: ChangeEvent) { new_note_title = e.target.value; }}/>
                    <textarea placeholder="Content" value={new_note_content}
                        onChange={lambda (e: ChangeEvent) { new_note_content = e.target.value; }}/>
                    <button type="submit">Create Note</button>
                </form>
            </div>

            <div class="notes-list">
                <h2>Your Notes ({notes.__len__()})</h2>
                {notes.__len__() == 0 and <p>No notes yet. Create one above!</p>}
                {[
                    <div key={n.id} class="note-item">
                        <h3>{n.title or "Untitled"}</h3>
                        <p>{n.content[:100] if n.content.__len__() > 100 else n.content}{n.content.__len__() > 100 and "..." or ""}</p>
                        <button onClick={lambda (e: MouseEvent) {
                            e.preventDefault();
                            view = "detail";
                            current_note = n;
                        }}>View</button>
                    </div>
                    for n in notes
                ]}
            </div>
        </div>}

        {view == "detail" and current_note and <div class="note-detail-view">
            <button class="back-btn" onClick={lambda (e: MouseEvent) {
                e.preventDefault();
                view = "list";
            }}>← Back</button>

            <div class="note-header">
                <h2>{current_note.title or "Untitled"}</h2>
                <button class="delete-btn" onClick={delete_current_note}>Delete</button>
            </div>

            <div class="note-content">
                <p>{current_note.content}</p>
            </div>

            <div class="ai-section">
                <h3>AI Assistant</h3>
                <button onClick={get_summary} disabled={loading_summary}>
                    {loading_summary and "Summarizing..." or "Summarize"}
                </button>
                {summary and <div class="summary">
                    <p><strong>Summary:</strong> {summary}</p>
                </div>}

                <form onSubmit={ask_ai}>
                    <input type="text" placeholder="Ask a question about your notes..."
                        value={ai_question}
                        onChange={lambda (e: ChangeEvent) { ai_question = e.target.value; }}/>
                    <button type="submit" disabled={loading_answer}>
                        {loading_answer and "Thinking..." or "Ask"}
                    </button>
                </form>
                {ai_answer and <div class="ai-answer">
                    <p><strong>Answer:</strong> {ai_answer}</p>
                </div>}
            </div>

            <div class="linking-section">
                <h3>Link Notes</h3>
                <form onSubmit={link_note_handler}>
                    <select value={linking_to}
                        onChange={lambda (e: ChangeEvent) { linking_to = e.target.value; }}>
                        <option value="">Select a note to link...</option>
                        {[
                            <option key={n.id} value={n.id}>{n.title or "Untitled"}</option>
                            for n in notes if n.id != current_note.id
                        ]}
                    </select>
                    <button type="submit">Link</button>
                </form>

                {related_notes.__len__() > 0 and <div class="related-notes">
                    <h4>Related Notes</h4>
                    <ul>
                        {[
                            <li key={n.id} onClick={lambda (e: MouseEvent) {
                                e.preventDefault();
                                view = "detail";
                                current_note = n;
                            }}>
                                <a class="note-link">{n.title or "Untitled"}</a>
                            </li>
                            for n in related_notes
                        ]}
                    </ul>
                </div>}
            </div>
        </div>}
    </div>;
}

def:pub get_styles -> str {
    return """
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
    }

    body {
        font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        min-height: 100vh;
        padding: 20px;
    }

    .auth-container {
        display: flex;
        justify-content: center;
        align-items: center;
        min-height: 100vh;
        padding: 20px;
    }

    .auth-box {
        background: white;
        padding: 40px;
        border-radius: 10px;
        box-shadow: 0 10px 25px rgba(0, 0, 0, 0.2);
        width: 100%;
        max-width: 400px;
    }

    .auth-box h1 {
        text-align: center;
        color: #333;
        margin-bottom: 30px;
        font-size: 28px;
    }

    .auth-box form {
        display: flex;
        flex-direction: column;
        gap: 15px;
    }

    .auth-box input {
        padding: 12px;
        border: 2px solid #e0e0e0;
        border-radius: 5px;
        font-size: 14px;
        transition: border-color 0.3s;
    }

    .auth-box input:focus {
        outline: none;
        border-color: #667eea;
    }

    .auth-box button {
        padding: 12px;
        background: #667eea;
        color: white;
        border: none;
        border-radius: 5px;
        font-size: 16px;
        font-weight: 600;
        cursor: pointer;
        transition: background 0.3s;
    }

    .auth-box button:hover {
        background: #764ba2;
    }

    .auth-box p {
        text-align: center;
        color: #666;
        font-size: 14px;
        margin-top: 20px;
    }

    .link-btn {
        background: none;
        color: #667eea;
        border: none;
        cursor: pointer;
        font-weight: 600;
        padding: 0;
        text-decoration: underline;
    }

    .link-btn:hover {
        color: #764ba2;
    }

    .error {
        background: #ffebee;
        color: #c62828;
        padding: 12px;
        border-radius: 5px;
        margin-bottom: 15px;
        border-left: 4px solid #c62828;
    }

    .success {
        background: #e8f5e9;
        color: #2e7d32;
        padding: 12px;
        border-radius: 5px;
        margin-bottom: 15px;
        border-left: 4px solid #2e7d32;
    }

    .notes-container {
        max-width: 1200px;
        margin: 0 auto;
        background: white;
        border-radius: 10px;
        box-shadow: 0 10px 25px rgba(0, 0, 0, 0.2);
        min-height: 100vh;
    }

    .notes-header {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        color: white;
        padding: 30px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        border-radius: 10px 10px 0 0;
    }

    .notes-header h1 {
        font-size: 32px;
    }

    .logout-btn {
        background: rgba(255, 255, 255, 0.2);
        color: white;
        border: 2px solid white;
        padding: 10px 20px;
        border-radius: 5px;
        cursor: pointer;
        font-weight: 600;
        transition: all 0.3s;
    }

    .logout-btn:hover {
        background: white;
        color: #667eea;
    }

    .notes-list-view {
        padding: 30px;
    }

    .create-section {
        margin-bottom: 40px;
        padding: 20px;
        background: #f5f5f5;
        border-radius: 8px;
    }

    .create-section h2 {
        margin-bottom: 20px;
        color: #333;
    }

    .create-section form {
        display: flex;
        flex-direction: column;
        gap: 15px;
    }

    .create-section input,
    .create-section textarea {
        padding: 12px;
        border: 2px solid #e0e0e0;
        border-radius: 5px;
        font-size: 14px;
        font-family: inherit;
    }

    .create-section input:focus,
    .create-section textarea:focus {
        outline: none;
        border-color: #667eea;
    }

    .create-section button {
        padding: 12px;
        background: #667eea;
        color: white;
        border: none;
        border-radius: 5px;
        font-size: 16px;
        font-weight: 600;
        cursor: pointer;
        transition: background 0.3s;
    }

    .create-section button:hover {
        background: #764ba2;
    }

    .notes-list h2 {
        color: #333;
        margin-bottom: 20px;
    }

    .note-item {
        padding: 20px;
        border: 2px solid #e0e0e0;
        border-radius: 8px;
        margin-bottom: 15px;
        cursor: pointer;
        transition: all 0.3s;
    }

    .note-item:hover {
        border-color: #667eea;
        box-shadow: 0 4px 12px rgba(102, 126, 234, 0.1);
    }

    .note-item h3 {
        color: #667eea;
        margin-bottom: 10px;
    }

    .note-item p {
        color: #666;
        font-size: 14px;
        margin-bottom: 10px;
    }

    .note-item button {
        padding: 8px 16px;
        background: #667eea;
        color: white;
        border: none;
        border-radius: 4px;
        cursor: pointer;
        font-weight: 600;
        transition: background 0.3s;
    }

    .note-item button:hover {
        background: #764ba2;
    }

    .note-detail-view {
        padding: 30px;
    }

    .back-btn {
        background: none;
        border: none;
        color: #667eea;
        font-size: 16px;
        font-weight: 600;
        cursor: pointer;
        margin-bottom: 20px;
    }

    .back-btn:hover {
        color: #764ba2;
    }

    .note-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 20px;
        padding-bottom: 20px;
        border-bottom: 2px solid #e0e0e0;
    }

    .note-header h2 {
        color: #333;
        font-size: 28px;
    }

    .delete-btn {
        background: #c62828;
        color: white;
        border: none;
        padding: 10px 20px;
        border-radius: 5px;
        cursor: pointer;
        font-weight: 600;
        transition: background 0.3s;
    }

    .delete-btn:hover {
        background: #ad1457;
    }

    .note-content {
        background: #f9f9f9;
        padding: 20px;
        border-radius: 8px;
        margin-bottom: 30px;
        line-height: 1.6;
        color: #333;
        white-space: pre-wrap;
        word-wrap: break-word;
    }

    .ai-section {
        background: #f0f4ff;
        padding: 20px;
        border-radius: 8px;
        margin-bottom: 30px;
        border-left: 4px solid #667eea;
    }

    .ai-section h3 {
        color: #667eea;
        margin-bottom: 15px;
    }

    .ai-section button {
        padding: 10px 20px;
        background: #667eea;
        color: white;
        border: none;
        border-radius: 5px;
        cursor: pointer;
        font-weight: 600;
        margin-bottom: 15px;
        transition: background 0.3s;
    }

    .ai-section button:hover:not(:disabled) {
        background: #764ba2;
    }

    .ai-section button:disabled {
        opacity: 0.6;
        cursor: not-allowed;
    }

    .ai-section form {
        display: flex;
        gap: 10px;
        margin-bottom: 15px;
    }

    .ai-section input {
        flex: 1;
        padding: 10px;
        border: 2px solid #e0e0e0;
        border-radius: 5px;
        font-size: 14px;
    }

    .ai-section input:focus {
        outline: none;
        border-color: #667eea;
    }

    .summary, .ai-answer {
        background: white;
        padding: 15px;
        border-radius: 5px;
        margin: 15px 0;
        border-left: 4px solid #667eea;
    }

    .summary p, .ai-answer p {
        color: #333;
        line-height: 1.6;
    }

    .linking-section {
        background: #fff3e0;
        padding: 20px;
        border-radius: 8px;
        border-left: 4px solid #f57c00;
    }

    .linking-section h3 {
        color: #f57c00;
        margin-bottom: 15px;
    }

    .linking-section form {
        display: flex;
        gap: 10px;
        margin-bottom: 20px;
    }

    .linking-section select {
        flex: 1;
        padding: 10px;
        border: 2px solid #e0e0e0;
        border-radius: 5px;
        font-size: 14px;
    }

    .linking-section select:focus {
        outline: none;
        border-color: #f57c00;
    }

    .linking-section button {
        padding: 10px 20px;
        background: #f57c00;
        color: white;
        border: none;
        border-radius: 5px;
        cursor: pointer;
        font-weight: 600;
        transition: background 0.3s;
    }

    .linking-section button:hover {
        background: #e65100;
    }

    .related-notes {
        margin-top: 20px;
    }

    .related-notes h4 {
        color: #333;
        margin-bottom: 10px;
    }

    .related-notes ul {
        list-style: none;
    }

    .related-notes li {
        padding: 10px;
        background: white;
        margin-bottom: 8px;
        border-radius: 5px;
        border-left: 3px solid #f57c00;
        cursor: pointer;
    }

    .note-link {
        color: #667eea;
        cursor: pointer;
        font-weight: 500;
        text-decoration: none;
    }

    .note-link:hover {
        text-decoration: underline;
        color: #764ba2;
    }

    @media (max-width: 768px) {
        .notes-header {
            flex-direction: column;
            gap: 15px;
        }

        .note-header {
            flex-direction: column;
            align-items: flex-start;
        }

        .linking-section form {
            flex-direction: column;
        }
    }
    """;
}
