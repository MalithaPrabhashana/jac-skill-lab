import from store { signup, login, add_note, get_notes, update_note, toggle_favorite, delete_note, Note }

def:pub app -> JsxElement {
    has user_id: str | None = None,
        auth_error: str = "",
        email_input: str = "",
        password_input: str = "",
        is_signup: bool = False,
        notes: list[Note] = [],
        new_title: str = "",
        new_text: str = "",
        add_error: str = "",
        edit_id: str | None = None,
        edit_title: str = "",
        edit_text: str = "",
        edit_error: str = "";

    async def load_notes {
        if user_id { notes = await get_notes(user_id); }
    }

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        auth_error = "";
        result = await login(email_input, password_input);
        if result is None {
            auth_error = "Invalid email or password";
            return;
        }
        user_id = result;
        email_input = "";
        password_input = "";
        await load_notes();
    }

    async def handle_signup(e: FormEvent) {
        e.preventDefault();
        auth_error = "";
        result = await signup(email_input, password_input);
        if result is None {
            auth_error = "Email already exists or invalid input";
            return;
        }
        user_id = result;
        email_input = "";
        password_input = "";
        is_signup = False;
        await load_notes();
    }

    async def handle_add_note(e: FormEvent) {
        e.preventDefault();
        add_error = "";
        if not user_id { return; }
        result = await add_note(user_id, new_title, new_text);
        if result is None {
            add_error = "Failed to add note";
            return;
        }
        new_title = "";
        new_text = "";
        await load_notes();
    }

    async def handle_update_note(e: FormEvent) {
        e.preventDefault();
        edit_error = "";
        if not user_id or not edit_id { return; }
        success = await update_note(user_id, edit_id, edit_title, edit_text);
        if not success {
            edit_error = "Failed to update note";
            return;
        }
        edit_id = None;
        edit_title = "";
        edit_text = "";
        await load_notes();
    }

    async def handle_delete(note_id: str) {
        if not user_id { return; }
        await delete_note(user_id, note_id);
        await load_notes();
    }

    async def handle_toggle_favorite(note_id: str) {
        if not user_id { return; }
        await toggle_favorite(user_id, note_id);
        await load_notes();
    }

    def handle_logout {
        user_id = None;
        notes = [];
        new_title = "";
        new_text = "";
        email_input = "";
        password_input = "";
    }

    if user_id is None {
        return <div>
            <h1>KeepNotes</h1>
            {auth_error and <div><p>{auth_error}</p></div>}
            <form onSubmit={lambda (e: FormEvent) { if is_signup { handle_signup(e); } else { handle_login(e); } }}>
                <input
                    type="email"
                    placeholder="Email"
                    value={email_input}
                    onChange={lambda (e: ChangeEvent) { email_input = e.target.value; }}
                    required={True}/>
                <input
                    type="password"
                    placeholder="Password"
                    value={password_input}
                    onChange={lambda (e: ChangeEvent) { password_input = e.target.value; }}
                    required={True}/>
                <button type="submit">
                    {is_signup if "Sign Up" else "Log In"}
                </button>
            </form>
            <p>
                {is_signup if "Already have an account?" else "Don't have an account?"}
                {" "}
                <button
                    type="button"
                    onClick={lambda { is_signup = not is_signup; auth_error = ""; }}>
                    {is_signup if "Log In" else "Sign Up"}
                </button>
            </p>
        </div>;
    } else {
        return <div>
            <h1>KeepNotes</h1>
            <button onClick={handle_logout}>Log Out</button>

            <h2>Add New Note</h2>
            {add_error and <div><p>{add_error}</p></div>}
            <form onSubmit={handle_add_note}>
                <input
                    type="text"
                    placeholder="Note Title"
                    value={new_title}
                    onChange={lambda (e: ChangeEvent) { new_title = e.target.value; }}
                    required={True}/>
                <textarea
                    placeholder="Note Text"
                    value={new_text}
                    onChange={lambda (e: ChangeEvent) { new_text = e.target.value; }}
                    required={True}/>
                <button type="submit">Add Note</button>
            </form>

            {edit_id is not None and
            <div>
                <h2>Edit Note</h2>
                {edit_error and <div><p>{edit_error}</p></div>}
                <form onSubmit={handle_update_note}>
                    <input
                        type="text"
                        placeholder="Note Title"
                        value={edit_title}
                        onChange={lambda (e: ChangeEvent) { edit_title = e.target.value; }}
                        required={True}/>
                    <textarea
                        placeholder="Note Text"
                        value={edit_text}
                        onChange={lambda (e: ChangeEvent) { edit_text = e.target.value; }}
                        required={True}/>
                    <button type="submit">Save</button>
                    <button
                        type="button"
                        onClick={lambda { edit_id = None; }}>
                        Cancel
                    </button>
                </form>
            </div>
            }

            <h2>Your Notes</h2>
            {len(notes) == 0 and <p>No notes yet. Create one above!</p>}
            {[
                <div key={jid(n)}>
                    <h3>{n.title}</h3>
                    <p>{n.text}</p>
                    <button
                        type="button"
                        onClick={lambda { handle_toggle_favorite(jid(n)); }}>
                        {n.favorite if "★ Favorite" else "☆ Not Favorite"}
                    </button>
                    <button
                        type="button"
                        onClick={lambda { edit_id = jid(n); edit_title = n.title; edit_text = n.text; }}>
                        Edit
                    </button>
                    <button
                        type="button"
                        onClick={lambda { handle_delete(jid(n)); }}>
                        Delete
                    </button>
                </div>
                for n in notes
            ]}
        </div>;
    }
}
