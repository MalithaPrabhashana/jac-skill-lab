import from store {
    User, Note, create_user, get_user, verify_user, create_note,
    get_user_notes, get_note, update_note, delete_note,
    link_notes, unlink_notes, get_related_notes, get_all_notes
}
import from ai { summarize_note, answer_question }

def:pub app -> JsxElement {
    has current_user: User | None = None,
        current_user_id: str = "",
        page: str = "login",
        notes: list[Note] = [],
        current_note: Note | None = None,
        current_note_id: str = "",
        related_notes: list[Note] = [],
        note_title: str = "",
        note_content: str = "",
        new_link_id: str = "",
        summary: str = "",
        qa_question: str = "",
        qa_answer: str = "",
        error: str = "",
        success_msg: str = "",
        all_notes: list[Note] = [],
        link_error: str = "";

    can with entry { load_all_notes(); }

    async def load_all_notes {
        all_notes = await get_all_notes();
    }

    async def register(e: FormEvent) {
        e.preventDefault();
        error = "";
        success_msg = "";
        username = note_title;
        password = note_content;
        if len(username) < 3 or len(password) < 3 {
            error = "Username and password must be at least 3 characters";
            return;
        }
        result: User | None = None;
        result = await create_user(username, password);
        if result is None {
            error = "Username already exists or invalid input";
            return;
        }
        success_msg = "Account created! Please log in.";
        note_title = "";
        note_content = "";
        page = "login";
    }

    async def login(e: FormEvent) {
        e.preventDefault();
        error = "";
        username = note_title;
        password = note_content;
        is_valid = await verify_user(username, password);
        if not is_valid {
            error = "Invalid username or password";
            return;
        }
        user = await get_user(username);
        if user is None {
            error = "User not found";
            return;
        }
        current_user = user;
        current_user_id = jid(user);
        page = "notes";
        note_title = "";
        note_content = "";
        await load_notes();
        summary = "";
        qa_answer = "";
    }

    async def load_notes {
        notes = await get_user_notes(current_user_id);
    }

    async def create_note_handler(e: FormEvent) {
        e.preventDefault();
        error = "";
        if not note_title.strip() or not note_content.strip() {
            error = "Title and content cannot be empty";
            return;
        }
        result: Note | None = None;
        result = await create_note(current_user_id, note_title, note_content);
        if result is None {
            error = "Failed to create note";
            return;
        }
        note_title = "";
        note_content = "";
        await load_notes();
        await load_all_notes();
    }

    async def view_note(note_id: str) {
        current_note_id = note_id;
        current_note = await get_note(note_id);
        related_notes = [];
        note_title = "";
        new_link_id = "";
        summary = "";
        qa_question = "";
        qa_answer = "";
        link_error = "";
        if current_note is not None {
            related_notes = await get_related_notes(note_id);
            note_title = current_note.title;
            note_content = current_note.content;
            page = "note_view";
        }
    }

    async def edit_note(e: FormEvent) {
        e.preventDefault();
        error = "";
        if not note_title.strip() or not note_content.strip() {
            error = "Title and content cannot be empty";
            return;
        }
        ok = await update_note(current_note_id, note_title, note_content);
        if not ok {
            error = "Failed to update note";
            return;
        }
        await load_notes();
        await view_note(current_note_id);
    }

    async def delete_note_handler {
        ok = await delete_note(current_note_id, current_user_id);
        if not ok {
            error = "Failed to delete note";
            return;
        }
        await load_notes();
        await load_all_notes();
        page = "notes";
        current_note_id = "";
        current_note = None;
    }

    async def add_link(e: FormEvent) {
        e.preventDefault();
        link_error = "";
        if not new_link_id.strip() {
            link_error = "Please select a note to link";
            return;
        }
        ok = await link_notes(current_note_id, new_link_id);
        if not ok {
            link_error = "Failed to create link";
            return;
        }
        new_link_id = "";
        await view_note(current_note_id);
    }

    async def remove_link(target_id: str) {
        ok = await unlink_notes(current_note_id, target_id);
        if not ok {
            link_error = "Failed to remove link";
            return;
        }
        await view_note(current_note_id);
    }

    async def get_summary {
        error = "";
        if current_note is None {
            error = "No note selected";
            return;
        }
        result = await summarize_note(current_note.title, current_note.content);
        summary = result;
    }

    async def answer_qa(e: FormEvent) {
        e.preventDefault();
        error = "";
        if not qa_question.strip() {
            error = "Please enter a question";
            return;
        }
        notes_text = "";
        for note in notes {
            notes_text = notes_text + "Title: " + note.title + "\n" + note.content + "\n\n";
        }
        result = await answer_question(notes_text, qa_question);
        qa_answer = result;
    }

    async def logout {
        current_user = None;
        current_user_id = "";
        page = "login";
        notes = [];
        current_note = None;
        note_title = "";
        note_content = "";
        error = "";
        summary = "";
        qa_answer = "";
        success_msg = "";
    }

    <div style={{minHeight: "100vh", backgroundColor: "#f5f5f5"}}>
        {page == "login" and (
            <div style={{maxWidth: "400px", margin: "100px auto", padding: "20px", backgroundColor: "white", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)"}}>
                <h1>Linked Notes</h1>
                <div style={{marginBottom: "20px"}}>
                    <button onClick={lambda { page = "login"; error = ""; }} style={{marginRight: "10px", padding: "8px 16px", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Login</button>
                    <button onClick={lambda { page = "register"; error = ""; }} style={{padding: "8px 16px", backgroundColor: "#6c757d", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Register</button>
                </div>
                {error and <p style={{color: "red", marginBottom: "10px"}}>{error}</p>}
                {success_msg and <p style={{color: "green", marginBottom: "10px"}}>{success_msg}</p>}
                {page == "login" and (
                    <form onSubmit={login}>
                        <input placeholder="Username" value={note_title} onChange={lambda (e: ChangeEvent) { note_title = e.target.value; }} style={{width: "100%", padding: "8px", marginBottom: "10px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box"}}/>
                        <input type="password" placeholder="Password" value={note_content} onChange={lambda (e: ChangeEvent) { note_content = e.target.value; }} style={{width: "100%", padding: "8px", marginBottom: "10px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box"}}/>
                        <button type="submit" style={{width: "100%", padding: "10px", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Login</button>
                    </form>
                )}
                {page == "register" and (
                    <form onSubmit={register}>
                        <input placeholder="Username" value={note_title} onChange={lambda (e: ChangeEvent) { note_title = e.target.value; }} style={{width: "100%", padding: "8px", marginBottom: "10px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box"}}/>
                        <input type="password" placeholder="Password" value={note_content} onChange={lambda (e: ChangeEvent) { note_content = e.target.value; }} style={{width: "100%", padding: "8px", marginBottom: "10px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box"}}/>
                        <button type="submit" style={{width: "100%", padding: "10px", backgroundColor: "#6c757d", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Register</button>
                    </form>
                )}
            </div>
        )}
        {(page == "notes" or page == "note_view") and current_user is not None and (
            <div style={{display: "flex", minHeight: "100vh"}}>
                <div style={{width: "250px", backgroundColor: "#2c3e50", color: "white", padding: "20px", overflowY: "auto"}}>
                    <h2 style={{marginTop: 0}}>Notes</h2>
                    <button onClick={lambda { page = "notes"; current_note_id = ""; }} style={{width: "100%", padding: "10px", marginBottom: "10px", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Create Note</button>
                    <button onClick={logout} style={{width: "100%", padding: "10px", marginBottom: "20px", backgroundColor: "#e74c3c", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Logout</button>
                    <ul style={{listStyle: "none", padding: 0, margin: 0}}>
                        {[
                            <li key={jid(n)} style={{marginBottom: "8px"}}>
                                <button onClick={lambda { view_note(jid(n)); }} style={{width: "100%", padding: "10px", backgroundColor: "transparent", color: "white", border: "1px solid #3498db", borderRadius: "4px", cursor: "pointer", textAlign: "left"}}>{n.title}</button>
                            </li>
                            for n in notes
                        ]}
                    </ul>
                </div>
                <div style={{flex: 1, padding: "20px"}}>
                    {page == "notes" and current_note_id == "" and (
                        <div style={{maxWidth: "800px", backgroundColor: "white", padding: "20px", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)"}}>
                            <h2>Create New Note</h2>
                            {error and <p style={{color: "red"}}>{error}</p>}
                            <form onSubmit={create_note_handler}>
                                <input placeholder="Note Title" value={note_title} onChange={lambda (e: ChangeEvent) { note_title = e.target.value; }} style={{width: "100%", padding: "10px", marginBottom: "10px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "16px"}}/>
                                <textarea placeholder="Note Content" value={note_content} onChange={lambda (e: ChangeEvent) { note_content = e.target.value; }} style={{width: "100%", padding: "10px", marginBottom: "10px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "200px", fontSize: "14px"}}/>
                                <button type="submit" style={{padding: "10px 20px", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Create Note</button>
                            </form>
                        </div>
                    )}
                    {page == "note_view" and current_note is not None and (
                        <div style={{display: "grid", gridTemplateColumns: "1fr 300px", gap: "20px"}}>
                            <div style={{backgroundColor: "white", padding: "20px", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)"}}>
                                <form onSubmit={edit_note}>
                                    <input placeholder="Note Title" value={note_title} onChange={lambda (e: ChangeEvent) { note_title = e.target.value; }} style={{width: "100%", padding: "10px", marginBottom: "10px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "20px", fontWeight: "bold"}}/>
                                    <textarea placeholder="Note Content" value={note_content} onChange={lambda (e: ChangeEvent) { note_content = e.target.value; }} style={{width: "100%", padding: "10px", marginBottom: "10px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", minHeight: "300px", fontSize: "14px"}}/>
                                    {error and <p style={{color: "red"}}>{error}</p>}
                                    <div style={{display: "flex", gap: "10px"}}>
                                        <button type="submit" style={{padding: "10px 20px", backgroundColor: "#27ae60", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Save</button>
                                        <button type="button" onClick={delete_note_handler} style={{padding: "10px 20px", backgroundColor: "#e74c3c", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Delete</button>
                                    </div>
                                </form>
                                <div style={{marginTop: "30px"}}>
                                    <h3>Link Notes</h3>
                                    {link_error and <p style={{color: "red"}}>{link_error}</p>}
                                    <form onSubmit={add_link}>
                                        <select value={new_link_id} onChange={lambda (e: ChangeEvent) { new_link_id = e.target.value; }} style={{width: "100%", padding: "8px", marginBottom: "10px", border: "1px solid #ddd", borderRadius: "4px"}}>
                                            <option value="">Select a note to link...</option>
                                            {[
                                                <option key={jid(n)} value={jid(n)}>{n.title}</option>
                                                for n in all_notes if jid(n) != current_note_id
                                            ]}
                                        </select>
                                        <button type="submit" style={{width: "100%", padding: "8px", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Add Link</button>
                                    </form>
                                    {len(related_notes) > 0 and (
                                        <div style={{marginTop: "20px"}}>
                                            <h4>Linked Notes:</h4>
                                            <ul style={{listStyle: "none", padding: 0}}>
                                                {[
                                                    <li key={jid(r)} style={{marginBottom: "10px", padding: "10px", backgroundColor: "#ecf0f1", borderRadius: "4px"}}>
                                                        <div style={{display: "flex", justifyContent: "space-between", alignItems: "center"}}>
                                                            <span style={{cursor: "pointer", color: "#3498db"}} onClick={lambda { view_note(jid(r)); }}>{r.title}</span>
                                                            <button type="button" onClick={lambda { remove_link(jid(r)); }} style={{padding: "4px 8px", backgroundColor: "#e74c3c", color: "white", border: "none", borderRadius: "3px", cursor: "pointer", fontSize: "12px"}}>Unlink</button>
                                                        </div>
                                                    </li>
                                                    for r in related_notes if jid(r) != current_note_id
                                                ]}
                                            </ul>
                                        </div>
                                    )}
                                </div>
                            </div>
                            <div style={{backgroundColor: "white", padding: "20px", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)", height: "fit-content", position: "sticky", top: "20px"}}>
                                <h3>AI Assistant</h3>
                                <button onClick={get_summary} style={{width: "100%", padding: "10px", marginBottom: "15px", backgroundColor: "#9b59b6", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}>Summarize</button>
                                {summary and (
                                    <div style={{marginBottom: "20px", padding: "10px", backgroundColor: "#ecf0f1", borderRadius: "4px"}}>
                                        <strong>Summary:</strong>
                                        <p style={{marginTop: "8px", marginBottom: 0}}>{summary}</p>
                                    </div>
                                )}
                                <form onSubmit={answer_qa} style={{marginTop: "15px"}}>
                                    <input placeholder="Ask a question..." value={qa_question} onChange={lambda (e: ChangeEvent) { qa_question = e.target.value; }} style={{width: "100%", padding: "8px", marginBottom: "8px", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "12px"}}/>
                                    <button type="submit" style={{width: "100%", padding: "8px", backgroundColor: "#3498db", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "12px"}}>Ask</button>
                                </form>
                                {qa_answer and (
                                    <div style={{marginTop: "15px", padding: "10px", backgroundColor: "#ecf0f1", borderRadius: "4px"}}>
                                        <strong>Answer:</strong>
                                        <p style={{marginTop: "8px", marginBottom: 0, fontSize: "12px"}}>{qa_answer}</p>
                                    </div>
                                )}
                                {error and <p style={{color: "red", fontSize: "12px"}}>{error}</p>}
                            </div>
                        </div>
                    )}
                </div>
            </div>
        )}
    </div>
}
