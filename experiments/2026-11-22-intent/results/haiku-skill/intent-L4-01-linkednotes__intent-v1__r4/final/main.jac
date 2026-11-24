import from models { Note }
import from auth { signup, login }
import from notes { create_note, list_notes, get_note, update_note, delete_note, add_link }
import from graph { get_related_notes }
import from ai { summarize_note, ask_about_notes }

def:pub app -> JsxElement {
    has current_user: str | None = None,
        page: str = "auth",
        notes: list[Note] = [],
        current_note: Note | None = None,
        related_notes: list[dict[str, str]] = [],
        auth_mode: str = "login",
        auth_username: str = "",
        auth_password: str = "",
        auth_error: str = "",
        note_title: str = "",
        note_content: str = "",
        summary: str = "",
        qa_question: str = "",
        qa_answer: str = "";

    can with entry {
        if current_user { load_notes(); }
    }

    async def load_notes {
        notes = await list_notes(current_user if current_user else "");
    }

    async def handle_signup(e: FormEvent) {
        e.preventDefault();
        if not auth_username.strip() or not auth_password.strip() {
            auth_error = "Required";
            return;
        }
        result = await signup(auth_username, auth_password);
        if result is None {
            auth_error = "User exists";
            return;
        }
        current_user = auth_username;
        auth_username = "";
        auth_password = "";
        auth_error = "";
        page = "notes";
        await load_notes();
    }

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        if not auth_username.strip() or not auth_password.strip() {
            auth_error = "Required";
            return;
        }
        result = await login(auth_username, auth_password);
        if result is None {
            auth_error = "Invalid";
            return;
        }
        current_user = auth_username;
        auth_username = "";
        auth_password = "";
        auth_error = "";
        page = "notes";
        await load_notes();
    }

    async def create_new(e: FormEvent) {
        e.preventDefault();
        if not note_title.strip() or not note_content.strip() { return; }
        result = await create_note(current_user if current_user else "", note_title, note_content);
        if result is not None {
            note_title = "";
            note_content = "";
            page = "notes";
            await load_notes();
        }
    }

    async def update_note_fn(e: FormEvent) {
        e.preventDefault();
        if current_note is not None {
            updated = await update_note(jid(current_note), note_title, note_content);
            if updated is not None {
                current_note = updated;
                page = "notes";
                await load_notes();
            }
        }
    }

    async def delete_note_fn {
        if current_note is not None {
            success = await delete_note(jid(current_note));
            if success {
                current_note = None;
                page = "notes";
                await load_notes();
            }
        }
    }

    async def view_note(note_id: str) {
        current_note = await get_note(note_id);
        related_notes = await get_related_notes(note_id);
        summary = "";
        qa_question = "";
        qa_answer = "";
        page = "view";
    }

    async def load_summary {
        if current_note is not None {
            summary = await summarize_note(current_note);
        }
    }

    async def ask_question(e: FormEvent) {
        e.preventDefault();
        if current_note is not None and qa_question.strip() {
            qa_answer = await ask_about_notes(qa_question, [current_note]);
        }
    }

    <div style={{"fontFamily": "system-ui", "maxWidth": "1000px", "margin": "0 auto", "padding": "20px"}}>
        {<div style={{"maxWidth": "400px", "margin": "50px auto"}}>
            <h1>LinkedNotes</h1>
            {<div>
                <h2>Login</h2>
                <form onSubmit={handle_login}>
                    <input type="text" placeholder="Username" value={auth_username} onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }} style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box"}} />
                    <input type="password" placeholder="Password" value={auth_password} onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }} style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box"}} />
                    <button type="submit" style={{"width": "100%", "padding": "10px", "backgroundColor": "#007bff", "color": "white", "border": "none", "cursor": "pointer"}}>Login</button>
                </form>
                {auth_error and <p style={{"color": "red"}}>{auth_error}</p>}
                <p><button type="button" onClick={lambda { auth_mode = "signup"; auth_error = ""; }} style={{"background": "none", "border": "none", "color": "blue", "cursor": "pointer", "textDecoration": "underline"}}>Sign up instead</button></p>
            </div> if auth_mode == "login" else <div>
                <h2>Sign Up</h2>
                <form onSubmit={handle_signup}>
                    <input type="text" placeholder="Username" value={auth_username} onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }} style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box"}} />
                    <input type="password" placeholder="Password" value={auth_password} onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }} style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box"}} />
                    <button type="submit" style={{"width": "100%", "padding": "10px", "backgroundColor": "#28a745", "color": "white", "border": "none", "cursor": "pointer"}}>Sign Up</button>
                </form>
                {auth_error and <p style={{"color": "red"}}>{auth_error}</p>}
                <p><button type="button" onClick={lambda { auth_mode = "login"; auth_error = ""; }} style={{"background": "none", "border": "none", "color": "blue", "cursor": "pointer", "textDecoration": "underline"}}>Login instead</button></p>
            </div>}
        </div> if page == "auth" else <div>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center", "marginBottom": "20px"}}>
                <h1>Notes</h1>
                <button onClick={lambda { page = "auth"; current_user = None; }} style={{"padding": "10px 20px", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "cursor": "pointer"}}>Logout</button>
            </div>

            {<div>
                <button onClick={lambda { page = "create"; note_title = ""; note_content = ""; }} style={{"padding": "10px 20px", "backgroundColor": "#007bff", "color": "white", "border": "none", "marginBottom": "20px", "cursor": "pointer"}}>+ New Note</button>
                <div style={{"display": "grid", "gridTemplateColumns": "repeat(auto-fill, minmax(280px, 1fr))", "gap": "15px"}}>
                    {[
                        <div key={jid(n)} style={{"border": "1px solid #ddd", "padding": "15px", "borderRadius": "8px"}}>
                            <h3 style={{"marginTop": "0", "marginBottom": "10px"}}>{n.title}</h3>
                            <p style={{"color": "#666", "marginBottom": "10px", "fontSize": "0.95em"}}>{n.content[:80]}...</p>
                            <button onClick={lambda { view_note(jid(n)); }} style={{"padding": "5px 10px", "backgroundColor": "#007bff", "color": "white", "border": "none", "marginRight": "5px", "cursor": "pointer"}}>View</button>
                            <button onClick={lambda { page = "edit"; current_note = n; note_title = n.title; note_content = n.content; }} style={{"padding": "5px 10px", "backgroundColor": "#28a745", "color": "white", "border": "none", "cursor": "pointer"}}>Edit</button>
                        </div>
                        for n in notes
                    ]}
                </div>
            </div> if page == "notes" else <div>
                {<div style={{"maxWidth": "600px"}}>
                    <h2>New Note</h2>
                    <form onSubmit={create_new}>
                        <input type="text" placeholder="Title" value={note_title} onChange={lambda (e: ChangeEvent) { note_title = e.target.value; }} style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box"}} />
                        <textarea placeholder="Content" value={note_content} onChange={lambda (e: ChangeEvent) { note_content = e.target.value; }} style={{"width": "100%", "padding": "10px", "minHeight": "300px", "marginBottom": "10px", "boxSizing": "border-box"}} />
                        <button type="submit" style={{"padding": "10px 20px", "backgroundColor": "#007bff", "color": "white", "border": "none", "cursor": "pointer", "marginRight": "5px"}}>Create</button>
                        <button type="button" onClick={lambda { page = "notes"; }} style={{"padding": "10px 20px", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "cursor": "pointer"}}>Cancel</button>
                    </form>
                </div> if page == "create" else <div style={{"maxWidth": "600px"}}>
                    <h2>Edit Note</h2>
                    <form onSubmit={update_note_fn}>
                        <input type="text" placeholder="Title" value={note_title} onChange={lambda (e: ChangeEvent) { note_title = e.target.value; }} style={{"width": "100%", "padding": "10px", "marginBottom": "10px", "boxSizing": "border-box"}} />
                        <textarea placeholder="Content" value={note_content} onChange={lambda (e: ChangeEvent) { note_content = e.target.value; }} style={{"width": "100%", "padding": "10px", "minHeight": "300px", "marginBottom": "10px", "boxSizing": "border-box"}} />
                        <button type="submit" style={{"padding": "10px 20px", "backgroundColor": "#28a745", "color": "white", "border": "none", "cursor": "pointer", "marginRight": "5px"}}>Save</button>
                        <button type="button" onClick={lambda { delete_note_fn(); }} style={{"padding": "10px 20px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "cursor": "pointer", "marginRight": "5px"}}>Delete</button>
                        <button type="button" onClick={lambda { page = "notes"; }} style={{"padding": "10px 20px", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "cursor": "pointer"}}>Cancel</button>
                    </form>
                </div>}
            </div>}

            {current_note is not None and page == "view" and <div style={{"display": "grid", "gridTemplateColumns": "2fr 1fr", "gap": "20px", "marginTop": "20px"}}>
                <div>
                    <h2>{current_note.title}</h2>
                    <p style={{"backgroundColor": "#f9f9f9", "padding": "15px", "borderRadius": "8px", "lineHeight": "1.6"}}>{current_note.content}</p>

                    <div style={{"marginTop": "20px"}}>
                        <h3>AI Summary</h3>
                        <button onClick={lambda { load_summary(); }} style={{"padding": "10px 20px", "backgroundColor": "#17a2b8", "color": "white", "border": "none", "cursor": "pointer"}}>Summarize</button>
                        {summary and <p style={{"marginTop": "10px", "backgroundColor": "#e7f3ff", "padding": "10px", "borderRadius": "4px"}}>{summary}</p>}
                    </div>

                    <div style={{"marginTop": "20px"}}>
                        <h3>Ask Question</h3>
                        <form onSubmit={ask_question}>
                            <input type="text" placeholder="Ask..." value={qa_question} onChange={lambda (e: ChangeEvent) { qa_question = e.target.value; }} style={{"width": "calc(100% - 110px)", "padding": "10px", "marginRight": "10px", "boxSizing": "border-box"}} />
                            <button type="submit" style={{"width": "100px", "padding": "10px", "backgroundColor": "#17a2b8", "color": "white", "border": "none", "cursor": "pointer"}}>Ask</button>
                        </form>
                        {qa_answer and <p style={{"marginTop": "10px", "backgroundColor": "#fff3cd", "padding": "10px", "borderRadius": "4px"}}>{qa_answer}</p>}
                    </div>

                    <button onClick={lambda { if current_note is not None { page = "edit"; note_title = current_note.title; note_content = current_note.content; } }} style={{"marginTop": "20px", "padding": "10px 20px", "backgroundColor": "#28a745", "color": "white", "border": "none", "cursor": "pointer", "marginRight": "5px"}}>Edit</button>
                    <button onClick={lambda { page = "notes"; current_note = None; }} style={{"marginTop": "20px", "padding": "10px 20px", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "cursor": "pointer"}}>Back</button>
                </div>

                <div>
                    <h3>Related Notes</h3>
                    {len(related_notes) > 0 and <ul style={{"listStyle": "none", "padding": "0"}}>
                        {[
                            <li key={rn["id"]} onClick={lambda { view_note(rn["id"]); }} style={{"marginBottom": "10px", "padding": "10px", "backgroundColor": "#f0f0f0", "borderRadius": "4px", "cursor": "pointer"}}>
                                <strong>{rn["title"]}</strong>
                            </li>
                            for rn in related_notes
                        ]}
                    </ul>}
                    {len(related_notes) == 0 and <p style={{"color": "#666"}}>No related notes</p>}
                </div>
            </div>}
        </div>}
    </div>
}
