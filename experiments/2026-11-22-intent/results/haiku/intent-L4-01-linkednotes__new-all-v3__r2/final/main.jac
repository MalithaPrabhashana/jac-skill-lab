import from store {
    signup, login, get_user, create_note, get_note, list_user_notes, update_note, delete_note,
    link_notes, unlink_notes, get_note_links, get_related_notes,
    summarize_note, answer_question,
    UserInfo, NoteInfo, RelatedNote, SummaryResponse, QAResponse,
    OutputConversionError
}

def:pub app -> JsxElement {
    has user: UserInfo | None = None,
        auth_mode: str = "login",
        auth_username: str = "",
        auth_email: str = "",
        auth_password: str = "",
        auth_confirm_password: str = "",
        auth_error: str = "",
        is_loading: bool = False,
        current_page: str = "auth",
        notes: list[NoteInfo] = [],
        current_note: NoteInfo | None = None,
        linked_notes: list[NoteInfo] = [],
        related_notes: list[RelatedNote] = [],
        new_note_title: str = "",
        new_note_content: str = "",
        edit_mode: bool = False,
        edit_title: str = "",
        edit_content: str = "",
        summary: str = "",
        qa_question: str = "",
        qa_answer: str = "",
        show_link_panel: bool = False,
        selected_to_link: str = "",
        link_description: str = "";

    can with entry { load_session(); }

    async def load_session {
    }

    async def handle_signup(username: str, email: str, password: str) {
        is_loading = True;
        auth_error = "";
        u = await signup(username, email, password);
        is_loading = False;
        if u {
            user = u;
            current_page = "notes";
            await load_notes();
        } else {
            auth_error = "Signup failed. Username or email may be taken.";
        }
    }

    async def handle_login(username: str, password: str) {
        is_loading = True;
        auth_error = "";
        u = await login(username, password);
        is_loading = False;
        if u {
            user = u;
            current_page = "notes";
            await load_notes();
        } else {
            auth_error = "Login failed. Check your username and password.";
        }
    }

    async def load_notes {
        if user is None { return; }
        notes = await list_user_notes(user.id);
    }

    async def handle_create_note {
        if user is None or new_note_title.strip() == "" { return; }
        note = await create_note(user.id, new_note_title, new_note_content);
        if note {
            await load_notes();
            current_note = note;
            linked_notes = [];
            related_notes = [];
            summary = "";
            new_note_title = "";
            new_note_content = "";
        }
    }

    async def handle_update_note {
        if user is None or current_note is None { return; }
        note = await update_note(current_note.id, user.id, edit_title, edit_content);
        if note {
            current_note = note;
            edit_mode = False;
            await load_notes();
        }
    }

    async def handle_delete_note {
        if user is None or current_note is None { return; }
        await delete_note(current_note.id, user.id);
        current_note = None;
        await load_notes();
    }

    async def view_note(note_id: str) {
        if user is None { return; }
        note = await get_note(note_id, user.id);
        if note {
            current_note = note;
            edit_title = note.title;
            edit_content = note.content;
            linked_notes = await get_note_links(note_id, user.id);
            related_notes = await get_related_notes(note_id, user.id);
            summary = "";
            qa_answer = "";
            qa_question = "";
            edit_mode = False;
            show_link_panel = False;
        }
    }

    async def handle_link_note {
        if user is None or current_note is None or selected_to_link.strip() == "" { return; }
        success = await link_notes(current_note.id, selected_to_link, user.id, link_description);
        if success {
            linked_notes = await get_note_links(current_note.id, user.id);
            related_notes = await get_related_notes(current_note.id, user.id);
            selected_to_link = "";
            link_description = "";
            show_link_panel = False;
        }
    }

    async def handle_unlink_note(to_id: str) {
        if user is None or current_note is None { return; }
        success = await unlink_notes(current_note.id, to_id, user.id);
        if success {
            linked_notes = await get_note_links(current_note.id, user.id);
            related_notes = await get_related_notes(current_note.id, user.id);
        }
    }

    async def generate_summary {
        if current_note is None { return; }
        is_loading = True;
        response = await summarize_note(current_note.content);
        if response {
            summary = response.summary;
        } else {
            summary = "Error generating summary";
        }
        is_loading = False;
    }

    async def ask_ai_question {
        if user is None or qa_question.strip() == "" { return; }
        is_loading = True;
        qa_answer = "";

        all_notes_text = "";
        for n in notes {
            all_notes_text = all_notes_text + "\n---\nTitle: " + n.title + "\n" + n.content;
        }

        response = await answer_question(all_notes_text, qa_question);
        if response {
            qa_answer = response.answer;
        } else {
            qa_answer = "Error answering question";
        }
        is_loading = False;
    }

    def:priv logout {
        user = None;
        current_page = "auth";
        current_note = None;
        notes = [];
        summary = "";
        auth_username = "";
        auth_password = "";
        auth_error = "";
    }

    <div style={{fontFamily: "system-ui, sans-serif", maxWidth: "1200px", margin: "0 auto", padding: "20px"}}>
        {user is None and current_page == "auth" and
            <div style={{maxWidth: "400px", margin: "50px auto", padding: "20px", border: "1px solid #ddd", borderRadius: "8px"}}>
                <h2>{auth_mode == "login" and "Login" or "Sign Up"}</h2>

                {auth_error and <div style={{color: "red", marginBottom: "10px", padding: "10px", backgroundColor: "#ffe6e6", borderRadius: "4px"}}>
                    {auth_error}
                </div>}

                <div style={{marginBottom: "15px"}}>
                    <label style={{display: "block", marginBottom: "5px"}}>Username</label>
                    <input
                        type="text"
                        value=auth_username
                        onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }}
                        style={{width: "100%", padding: "8px", boxSizing: "border-box"}}
                        disabled=is_loading
                    />
                </div>

                {auth_mode == "signup" and <div style={{marginBottom: "15px"}}>
                    <label style={{display: "block", marginBottom: "5px"}}>Email</label>
                    <input
                        type="email"
                        value=auth_email
                        onChange={lambda (e: ChangeEvent) { auth_email = e.target.value; }}
                        style={{width: "100%", padding: "8px", boxSizing: "border-box"}}
                        disabled=is_loading
                    />
                </div>}

                <div style={{marginBottom: "15px"}}>
                    <label style={{display: "block", marginBottom: "5px"}}>Password</label>
                    <input
                        type="password"
                        value=auth_password
                        onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }}
                        style={{width: "100%", padding: "8px", boxSizing: "border-box"}}
                        disabled=is_loading
                    />
                </div>

                {auth_mode == "signup" and <div style={{marginBottom: "15px"}}>
                    <label style={{display: "block", marginBottom: "5px"}}>Confirm Password</label>
                    <input
                        type="password"
                        value=auth_confirm_password
                        onChange={lambda (e: ChangeEvent) { auth_confirm_password = e.target.value; }}
                        style={{width: "100%", padding: "8px", boxSizing: "border-box"}}
                        disabled=is_loading
                    />
                </div>}

                <button
                    onClick={lambda {
                        if auth_mode == "login" {
                            handle_login(auth_username, auth_password);
                        } else {
                            if auth_password == auth_confirm_password {
                                handle_signup(auth_username, auth_email, auth_password);
                            }
                        }
                    }}
                    style={{width: "100%", padding: "10px", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}
                    disabled=is_loading
                >
                    {is_loading and "Loading..." or (auth_mode == "login" and "Login" or "Sign Up")}
                </button>

                <p style={{textAlign: "center", marginTop: "15px"}}>
                    {auth_mode == "login" and
                        <span>Don't have an account? <a onClick={lambda { auth_mode = "signup"; }} style={{cursor: "pointer", color: "#007bff"}}>Sign up</a></span>}
                    {auth_mode == "signup" and
                        <span>Already have an account? <a onClick={lambda { auth_mode = "login"; }} style={{cursor: "pointer", color: "#007bff"}}>Login</a></span>}
                </p>
            </div>}

        {user is not None and current_page == "notes" and <div>
            <div style={{display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "20px"}}>
                <h1>Linked Notes</h1>
                <div>
                    <span style={{marginRight: "20px"}}>Welcome, {user.username}!</span>
                    <button onClick={lambda { logout(); }} style={{padding: "8px 16px", cursor: "pointer"}}>Logout</button>
                </div>
            </div>

            <div style={{display: "grid", gridTemplateColumns: "300px 1fr", gap: "20px"}}>
                <div style={{borderRight: "1px solid #ccc", paddingRight: "20px"}}>
                    <h3>Your Notes</h3>
                    <div style={{maxHeight: "600px", overflowY: "auto"}}>
                        {len(notes) == 0 and <p style={{color: "#666"}}>No notes yet</p>}
                        {[
                            <div
                                key={n.id}
                                onClick={lambda { view_note(n.id); }}
                                style={{
                                    padding: "10px",
                                    marginBottom: "10px",
                                    backgroundColor: "#f5f5f5",
                                    borderRadius: "4px",
                                    cursor: "pointer",
                                    borderLeft: "3px solid #007bff"
                                }}
                            >
                                <strong>{n.title}</strong>
                                <p style={{fontSize: "0.85em", color: "#666", margin: "5px 0 0 0"}}>
                                    {n.content[0:50]}...
                                </p>
                            </div>
                            for n in notes
                        ]}
                    </div>

                    <div style={{marginTop: "20px", padding: "15px", backgroundColor: "#f9f9f9", borderRadius: "4px"}}>
                        <h4>New Note</h4>
                        <input
                            type="text"
                            placeholder="Note title"
                            value=new_note_title
                            onChange={lambda (e: ChangeEvent) { new_note_title = e.target.value; }}
                            style={{width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box"}}
                        />
                        <textarea
                            placeholder="Note content"
                            value=new_note_content
                            onChange={lambda (e: ChangeEvent) { new_note_content = e.target.value; }}
                            style={{width: "100%", height: "80px", padding: "8px", marginBottom: "10px", boxSizing: "border-box"}}
                        />
                        <button
                            onClick={lambda { handle_create_note(); }}
                            style={{width: "100%", padding: "8px", backgroundColor: "#28a745", color: "white", border: "none", borderRadius: "4px", cursor: "pointer"}}
                        >
                            Create Note
                        </button>
                    </div>
                </div>

                <div>
                    {current_note is None and
                        <div style={{textAlign: "center", color: "#666", padding: "40px"}}>
                            <p>Select a note or create a new one to get started</p>
                        </div>}

                    {current_note is not None and
                        <div>
                            <div style={{marginBottom: "20px"}}>
                                {not edit_mode and <div>
                                    <h2>{current_note.title}</h2>
                                    <div style={{color: "#666", fontSize: "0.9em", marginBottom: "15px"}}>
                                        Updated: {current_note.updated_at}
                                    </div>
                                    <div style={{whiteSpace: "preWrap", lineHeight: "1.6", marginBottom: "20px", padding: "15px", backgroundColor: "#f9f9f9", borderRadius: "4px"}}>
                                        {current_note.content}
                                    </div>
                                    <div style={{display: "flex", gap: "10px"}}>
                                        <button onClick={lambda {
                                            if current_note is not None {
                                                edit_mode = True;
                                                edit_title = current_note.title;
                                                edit_content = current_note.content;
                                            }
                                        }} style={{padding: "8px 16px", cursor: "pointer"}}>Edit</button>
                                        <button onClick={lambda { handle_delete_note(); }} style={{padding: "8px 16px", backgroundColor: "#dc3545", color: "white", cursor: "pointer"}}>Delete</button>
                                        <button onClick={lambda { generate_summary(); }} disabled=is_loading style={{padding: "8px 16px", cursor: "pointer"}}>
                                            {is_loading and "Summarizing..." or "Summarize with AI"}
                                        </button>
                                    </div>
                                </div>}

                                {edit_mode and <div>
                                    <input
                                        type="text"
                                        value=edit_title
                                        onChange={lambda (e: ChangeEvent) { edit_title = e.target.value; }}
                                        style={{width: "100%", fontSize: "1.5em", padding: "8px", marginBottom: "10px", boxSizing: "border-box"}}
                                    />
                                    <textarea
                                        value=edit_content
                                        onChange={lambda (e: ChangeEvent) { edit_content = e.target.value; }}
                                        style={{width: "100%", height: "300px", padding: "8px", marginBottom: "10px", boxSizing: "border-box", fontFamily: "monospace"}}
                                    />
                                    <div style={{display: "flex", gap: "10px"}}>
                                        <button
                                            onClick={lambda { handle_update_note(); }}
                                            style={{padding: "8px 16px", backgroundColor: "#28a745", color: "white", cursor: "pointer"}}
                                        >
                                            Save
                                        </button>
                                        <button onClick={lambda { edit_mode = False; }} style={{padding: "8px 16px", cursor: "pointer"}}>Cancel</button>
                                    </div>
                                </div>}
                            </div>

                            {summary and <div style={{marginBottom: "20px", padding: "15px", backgroundColor: "#e7f3ff", borderRadius: "4px", borderLeft: "4px solid #2196F3"}}>
                                <h4 style={{margin: "0 0 10px 0"}}>AI Summary</h4>
                                <p>{summary}</p>
                            </div>}

                            <div style={{marginBottom: "20px"}}>
                                <h3>Ask AI About Your Notes</h3>
                                <input
                                    type="text"
                                    placeholder="Ask a question about your notes..."
                                    value=qa_question
                                    onChange={lambda (e: ChangeEvent) { qa_question = e.target.value; }}
                                    style={{width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box"}}
                                />
                                <button onClick={lambda { ask_ai_question(); }} disabled=is_loading style={{padding: "8px 16px", cursor: "pointer"}}>
                                    {is_loading and "Thinking..." or "Ask AI"}
                                </button>
                                {qa_answer and <div style={{marginTop: "10px", padding: "15px", backgroundColor: "#f0f0f0", borderRadius: "4px"}}>
                                    <p>{qa_answer}</p>
                                </div>}
                            </div>

                            <div style={{marginBottom: "20px"}}>
                                <h3>Direct Links</h3>
                                <button onClick={lambda { show_link_panel = not show_link_panel; }} style={{padding: "8px 16px", cursor: "pointer", marginBottom: "10px"}}>
                                    {show_link_panel and "Hide" or "Add Link"}
                                </button>

                                {show_link_panel and <div style={{padding: "15px", backgroundColor: "#f9f9f9", borderRadius: "4px", marginBottom: "10px"}}>
                                    <select
                                        value=selected_to_link
                                        onChange={lambda (e: ChangeEvent) { selected_to_link = e.target.value; }}
                                        style={{width: "100%", padding: "8px", marginBottom: "10px"}}
                                    >
                                        <option value="">Select a note to link to...</option>
                                        {[
                                            <option key={n.id} value={n.id}>{n.title}</option>
                                            for n in notes
                                            if n.id != current_note.id
                                        ]}
                                    </select>
                                    <input
                                        type="text"
                                        placeholder="Link description (optional)"
                                        value=link_description
                                        onChange={lambda (e: ChangeEvent) { link_description = e.target.value; }}
                                        style={{width: "100%", padding: "8px", marginBottom: "10px", boxSizing: "border-box"}}
                                    />
                                    <button
                                        onClick={lambda { handle_link_note(); }}
                                        style={{width: "100%", padding: "8px", backgroundColor: "#007bff", color: "white", cursor: "pointer"}}
                                    >
                                        Link Note
                                    </button>
                                </div>}

                                {len(linked_notes) > 0 and <div>
                                    <h4>Linked Notes</h4>
                                    {[
                                        <div key={n.id} style={{padding: "10px", marginBottom: "8px", backgroundColor: "#f0f0f0", borderRadius: "4px", display: "flex", justifyContent: "space-between"}}>
                                            <span>{n.title}</span>
                                            <button onClick={lambda { handle_unlink_note(n.id); }} style={{padding: "4px 8px", backgroundColor: "#dc3545", color: "white", cursor: "pointer", border: "none", borderRadius: "2px"}}>Remove</button>
                                        </div>
                                        for n in linked_notes
                                    ]}
                                </div>}
                            </div>

                            {len(related_notes) > 0 and <div>
                                <h3>Related Notes (through links)</h3>
                                <div style={{display: "grid", gridTemplateColumns: "1fr 1fr", gap: "10px"}}>
                                    {[
                                        <div key={r.id} style={{padding: "10px", backgroundColor: "#f5f5f5", borderRadius: "4px", fontSize: "0.9em"}}>
                                            <strong>{r.title}</strong>
                                            <p style={{margin: "5px 0 0 0", color: "#666"}}>
                                                {r.distance} {r.distance == 1 and "hop" or "hops"}
                                            </p>
                                        </div>
                                        for r in related_notes
                                    ]}
                                </div>
                            </div>}
                        </div>}
                </div>
            </div>
        </div>}
    </div>
}
