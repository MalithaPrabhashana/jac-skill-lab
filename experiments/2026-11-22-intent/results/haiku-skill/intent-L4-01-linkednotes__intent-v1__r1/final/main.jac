import from models.user { User }
import from models.note { Note }
import from models.ai { summarize_note, answer_question }

glob current_user: User | None = None;

def _hash_password(password: str) -> str {
    h = 0;
    for c in password {
        h = ((h << 5) - h) + ord(c);
        h = h & h;
    }
    return str(abs(h));
}

def _verify_password(password: str, hash: str) -> bool {
    return _hash_password(password) == hash;
}

def:pub signup(username: str, password: str) -> bool {
    if not username.strip() or not password.strip() { return False; }
    for u in [root -->][?:User] {
        if u.username == username { return False; }
    }
    root ++> User(username=username.strip(), password_hash=_hash_password(password));
    return True;
}

def:pub login(username: str, password: str) -> bool {
    for u in [root -->][?:User] {
        if u.username == username and _verify_password(password, u.password_hash) {
            current_user = u;
            return True;
        }
    }
    return False;
}

def:pub logout {
    current_user = None;
}

def:pub get_current_user -> User | None {
    return current_user;
}

def:pub add_note(title: str, content: str) -> Note | None {
    if current_user is None or not title.strip() { return None; }
    note = root ++> Note(title=title.strip(), content=content);
    current_user ++> note;
    return note;
}

def:pub update_note(note_id: str, title: str, content: str) -> bool {
    if current_user is None { return False; }
    for n in [current_user -->][?:Note] {
        if jid(n) == note_id {
            n.title = title.strip();
            n.content = content;
            return True;
        }
    }
    return False;
}

def:pub delete_note(note_id: str) -> bool {
    if current_user is None { return False; }
    for n in [current_user -->][?:Note] {
        if jid(n) == note_id {
            del n;
            return True;
        }
    }
    return False;
}

def:pub get_note_by_id(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id { return n; }
    }
    return None;
}

def:pub list_user_notes -> list[Note] {
    if current_user is None { return []; }
    return [current_user -->][?:Note];
}

def:pub link_notes(from_id: str, to_id: str) -> bool {
    if current_user is None { return False; }
    from_note = get_note_by_id(from_id);
    to_note = get_note_by_id(to_id);
    if from_note is None or to_note is None { return False; }
    from_note ++> to_note;
    return True;
}

def:pub unlink_notes(from_id: str, to_id: str) -> bool {
    if current_user is None { return False; }
    from_note = get_note_by_id(from_id);
    if from_note is None { return False; }
    for n in [from_note -->][?:Note] {
        if jid(n) == to_id {
            del n;
            return True;
        }
    }
    return False;
}

def:pub get_related_notes(note_id: str) -> list[Note] {
    note = get_note_by_id(note_id);
    if note is None { return []; }
    related = [n for n in [note -->][?:Note] if jid(n) != note_id];
    return related;
}

def:pub app -> JsxElement {
    has user: any = None,
        page: str = "login",
        notes: list[any] = [],
        current_note: any = None,
        related_notes: list[any] = [],
        new_title: str = "",
        new_content: str = "",
        summary: str = "",
        qa_question: str = "",
        qa_answer: str = "",
        link_target: str = "",
        error: str = "";

    can with entry {
        load_user();
    }

    async def load_user {
        user = await get_current_user();
        if user is not None {
            await load_notes();
            page = "notes";
        }
    }

    async def load_notes {
        notes = await list_user_notes();
    }

    async def handle_signup(username: str, password: str) {
        error = "";
        if await signup(username, password) {
            if await login(username, password) {
                user = await get_current_user();
                await load_notes();
                page = "notes";
            }
        } else {
            error = "Signup failed";
        }
    }

    async def handle_login(username: str, password: str) {
        error = "";
        if await login(username, password) {
            user = await get_current_user();
            await load_notes();
            page = "notes";
        } else {
            error = "Invalid credentials";
        }
    }

    async def handle_logout {
        await logout();
        user = None;
        page = "login";
        notes = [];
        current_note = None;
    }

    async def handle_add_note {
        if new_title.strip() {
            if await add_note(new_title, new_content) {
                new_title = "";
                new_content = "";
                await load_notes();
            }
        }
    }

    async def handle_update_note {
        if current_note and await update_note(jid(current_note), new_title, new_content) {
            current_note = await get_note_by_id(jid(current_note));
            new_title = "";
            new_content = "";
        }
    }

    async def handle_delete_note {
        if current_note and await delete_note(jid(current_note)) {
            await load_notes();
            current_note = None;
            page = "notes";
        }
    }

    async def view_note(note_id: str) {
        note = await get_note_by_id(note_id);
        if note {
            current_note = note;
            new_title = note.title;
            new_content = note.content;
            summary = "";
            qa_question = "";
            qa_answer = "";
            related_notes = await get_related_notes(note_id);
            page = "note-detail";
        }
    }

    async def handle_summarize {
        if current_note {
            summary = await summarize_note(current_note.title, current_note.content);
        }
    }

    async def handle_qa {
        if current_note and qa_question.strip() {
            notes_text = current_note.content;
            for related in related_notes {
                notes_text = notes_text + "\n---\n" + related.content;
            }
            qa_answer = await answer_question(qa_question, notes_text);
        }
    }

    async def handle_link {
        if current_note and link_target.strip() {
            if await link_notes(jid(current_note), link_target) {
                link_target = "";
                related_notes = await get_related_notes(jid(current_note));
            }
        }
    }

    return (
        <div>
            {page == "login" and
                <LoginPage on_signup={handle_signup} on_login={handle_login} error={error}/>
            }
            {page == "notes" and
                <NotesListPage
                    notes={notes}
                    on_add={handle_add_note}
                    on_view={view_note}
                    on_logout={handle_logout}
                    new_title={new_title}
                    new_content={new_content}
                    set_title={lambda (t: str) { new_title = t; }}
                    set_content={lambda (c: str) { new_content = c; }}
                />
            }
            {page == "note-detail" and
                <NoteDetailPage
                    note={current_note}
                    related_notes={related_notes}
                    on_back={lambda { page = "notes"; current_note = None; }}
                    on_update={handle_update_note}
                    on_delete={handle_delete_note}
                    on_view_related={view_note}
                    on_summarize={handle_summarize}
                    on_qa={handle_qa}
                    on_link={handle_link}
                    title={new_title}
                    content={new_content}
                    set_title={lambda (t: str) { new_title = t; }}
                    set_content={lambda (c: str) { new_content = c; }}
                    summary={summary}
                    qa_question={qa_question}
                    set_qa_question={lambda (q: str) { qa_question = q; }}
                    qa_answer={qa_answer}
                    link_target={link_target}
                    set_link_target={lambda (t: str) { link_target = t; }}
                />
            }
        </div>
    );
}

def LoginPage(on_signup: Callable, on_login: Callable, error: str) -> JsxElement {
    has username: str = "",
        password: str = "",
        mode: str = "login";

    <div style={{"maxWidth": "400px", "margin": "50px auto", "fontFamily": "sans-serif"}}>
        <h1>{"Login" if mode == "login" else "Sign Up"}</h1>
        {error and <p style={{"color": "red"}}>{error}</p>}
        <div style={{"marginBottom": "20px"}}>
            <label>Username: </label>
            <input
                type="text"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={{"width": "100%", "padding": "8px"}}
            />
        </div>
        <div style={{"marginBottom": "20px"}}>
            <label>Password: </label>
            <input
                type="password"
                value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={{"width": "100%", "padding": "8px"}}
            />
        </div>
        <button
            onClick={lambda {
                if mode == "login" { on_login(username, password); }
                else { on_signup(username, password); }
                username = "";
                password = "";
            }}
            style={{"padding": "10px 20px", "marginRight": "10px", "cursor": "pointer"}}
        >
            {"Login" if mode == "login" else "Sign Up"}
        </button>
        <button
            onClick={lambda { mode = "signup" if mode == "login" else "login"; }}
            style={{"padding": "10px 20px", "cursor": "pointer"}}
        >
            {"Need to sign up?" if mode == "login" else "Already have an account?"}
        </button>
    </div>
}

def NotesListPage(notes: list[any], on_add: Callable, on_view: Callable, on_logout: Callable,
                   new_title: str, new_content: str, set_title: Callable, set_content: Callable) -> JsxElement {
    <div style={{"fontFamily": "sans-serif", "padding": "20px"}}>
        <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
            <h1>My Notes</h1>
            <button onClick={lambda (e: MouseEvent) { on_logout(); }} style={{"padding": "10px 20px", "cursor": "pointer"}}>Logout</button>
        </div>

        <div style={{"marginBottom": "30px", "padding": "20px", "border": "1px solid #ccc", "borderRadius": "8px"}}>
            <h2>New Note</h2>
            <input
                type="text"
                placeholder="Title"
                value={new_title}
                onChange={lambda (e: ChangeEvent) { set_title(e.target.value); }}
                style={{"width": "100%", "padding": "8px", "marginBottom": "10px", "boxSizing": "border-box"}}
            />
            <textarea
                placeholder="Content"
                value={new_content}
                onChange={lambda (e: ChangeEvent) { set_content(e.target.value); }}
                style={{"width": "100%", "padding": "8px", "height": "100px", "marginBottom": "10px", "boxSizing": "border-box"}}
            />
            <button onClick={lambda (e: MouseEvent) { on_add(); }} style={{"padding": "10px 20px", "cursor": "pointer"}}>Add Note</button>
        </div>

        <div>
            <h2>Notes ({len(notes)})</h2>
            {[
                <div key={jid(n)} style={{"padding": "15px", "border": "1px solid #ddd", "marginBottom": "10px", "borderRadius": "4px", "cursor": "pointer"}}
                     onClick={lambda { on_view(jid(n)); }}>
                    <h3 style={{"margin": "0 0 5px 0"}}>{n.title}</h3>
                    <p style={{"margin": "0", "color": "#666", "overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}>{n.content}</p>
                </div>
                for n in notes
            ] if notes else [<p>No notes yet. Create one above!</p>]}
        </div>
    </div>
}

def NoteDetailPage(note: any, related_notes: list[any], on_back: Callable, on_update: Callable, on_delete: Callable,
                    on_view_related: Callable, on_summarize: Callable, on_qa: Callable, on_link: Callable,
                    title: str, content: str, set_title: Callable, set_content: Callable,
                    summary: str, qa_question: str, set_qa_question: Callable, qa_answer: str,
                    link_target: str, set_link_target: Callable) -> JsxElement {
    <div style={{"fontFamily": "sans-serif", "padding": "20px", "maxWidth": "1200px", "margin": "0 auto"}}>
        <button onClick={lambda (e: MouseEvent) { on_back(); }} style={{"padding": "8px 16px", "marginBottom": "20px", "cursor": "pointer"}}>← Back</button>

        <div style={{"display": "grid", "gridTemplateColumns": "2fr 1fr", "gap": "20px"}}>
            <div>
                <div style={{"marginBottom": "20px"}}>
                    <input
                        type="text"
                        value={title}
                        onChange={lambda (e: ChangeEvent) { set_title(e.target.value); }}
                        style={{"fontSize": "24px", "fontWeight": "bold", "width": "100%", "padding": "8px", "marginBottom": "10px"}}
                    />
                    <textarea
                        value={content}
                        onChange={lambda (e: ChangeEvent) { set_content(e.target.value); }}
                        style={{"width": "100%", "padding": "8px", "height": "300px", "minHeight": "300px"}}
                    />
                    <div style={{"marginTop": "10px"}}>
                        <button onClick={lambda (e: MouseEvent) { on_update(); }} style={{"padding": "8px 16px", "marginRight": "10px", "cursor": "pointer"}}>Update</button>
                        <button onClick={lambda (e: MouseEvent) { on_delete(); }} style={{"padding": "8px 16px", "backgroundColor": "#ff6b6b", "color": "white", "cursor": "pointer"}}>Delete</button>
                    </div>
                </div>

                <div style={{"marginTop": "30px", "padding": "20px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
                    <h3>AI Tools</h3>
                    <div style={{"marginBottom": "20px"}}>
                        <h4>Summarize</h4>
                        <button onClick={lambda (e: MouseEvent) { on_summarize(); }} style={{"padding": "8px 16px", "cursor": "pointer"}}>Generate Summary</button>
                        {summary and <p style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "white", "borderRadius": "4px"}}>{summary}</p>}
                    </div>

                    <div>
                        <h4>Ask a Question</h4>
                        <input
                            type="text"
                            placeholder="Ask about your notes..."
                            value={qa_question}
                            onChange={lambda (e: ChangeEvent) { set_qa_question(e.target.value); }}
                            style={{"width": "100%", "padding": "8px", "marginBottom": "10px"}}
                        />
                        <button onClick={lambda (e: MouseEvent) { on_qa(); }} style={{"padding": "8px 16px", "cursor": "pointer"}}>Ask</button>
                        {qa_answer and <p style={{"marginTop": "10px", "padding": "10px", "backgroundColor": "white", "borderRadius": "4px"}}>{qa_answer}</p>}
                    </div>
                </div>
            </div>

            <div>
                <div style={{"padding": "20px", "backgroundColor": "#f9f9f9", "borderRadius": "8px"}}>
                    <h3>Link to Another Note</h3>
                    <select
                        value={link_target}
                        onChange={lambda (e: ChangeEvent) { set_link_target(e.target.value); }}
                        style={{"width": "100%", "padding": "8px", "marginBottom": "10px"}}
                    >
                        <option value="">Select a note...</option>
                    </select>
                    <button onClick={lambda (e: MouseEvent) { on_link(); }} style={{"width": "100%", "padding": "8px", "cursor": "pointer"}}>Link Note</button>
                </div>

                <div style={{"marginTop": "20px", "padding": "20px", "backgroundColor": "#f0f8ff", "borderRadius": "8px"}}>
                    <h3>Related Notes ({len(related_notes)})</h3>
                    {[
                        <div key={jid(n)} style={{"padding": "10px", "backgroundColor": "white", "marginBottom": "10px", "borderRadius": "4px", "cursor": "pointer", "borderLeft": "4px solid #0066cc"}}
                             onClick={lambda { on_view_related(jid(n)); }}>
                            <p style={{"margin": "0", "fontWeight": "bold"}}>{n.title}</p>
                            <p style={{"margin": "5px 0 0 0", "fontSize": "12px", "color": "#666", "overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}>{n.content}</p>
                        </div>
                        for n in related_notes
                    ] if related_notes else [<p>No related notes yet. Link some above!</p>]}
                </div>
            </div>
        </div>
    </div>
}
