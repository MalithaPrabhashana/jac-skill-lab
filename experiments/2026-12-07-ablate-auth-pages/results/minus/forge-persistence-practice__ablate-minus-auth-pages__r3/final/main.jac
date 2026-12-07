import from store { signup, login, add_note, get_notes, NoteData }

def:pub app -> JsxElement {
    has user_id: str | None = None,
        username: str = "",
        password: str = "",
        notes: list[NoteData] = [],
        edit_title: str = "",
        edit_text: str = "";

    can with entry { }

    async def load_notes {
        if user_id is None { return; }
        notes = await get_notes(user_id);
    }

    async def handle_signup(e: FormEvent) {
        e.preventDefault();
        await signup(username, password);
        username = "";
        password = "";
    }

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        uid = await login(username, password);
        if uid is not None {
            user_id = uid;
            username = "";
            password = "";
            await load_notes();
        }
    }

    async def handle_add_note(e: FormEvent) {
        e.preventDefault();
        if user_id is None { return; }
        result = await add_note(user_id, edit_title, edit_text);
        if result is not None {
            edit_title = "";
            edit_text = "";
            await load_notes();
        }
    }

    def handle_logout {
        user_id = None;
        notes = [];
    }

    <div style={dict(padding="30px", maxWidth="500px", margin="0 auto", fontFamily="Arial, sans-serif")}>
        <h1>Keep Notes</h1>
        <p>Status: {user_id is not None and "Logged In" or "Logged Out"}</p>
        <p>Notes: {len(notes)}</p>

        <hr/>

        <form onSubmit={handle_login} style={dict(marginBottom="30px")}>
            <h3>Login</h3>
            <input type="text" placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={dict(width="100%", padding="8px", marginBottom="10px", boxSizing="border-box")}/>
            <input type="password" placeholder="Password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={dict(width="100%", padding="8px", marginBottom="10px", boxSizing="border-box")}/>
            <button type="submit" style={dict(padding="10px 20px", backgroundColor="#2196F3", color="white", border="none", cursor="pointer")}>Login</button>
        </form>

        <form onSubmit={handle_signup} style={dict(marginBottom="30px")}>
            <h3>Sign Up</h3>
            <input type="text" placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                style={dict(width="100%", padding="8px", marginBottom="10px", boxSizing="border-box")}/>
            <input type="password" placeholder="Password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                style={dict(width="100%", padding="8px", marginBottom="10px", boxSizing="border-box")}/>
            <button type="submit" style={dict(padding="10px 20px", backgroundColor="#4CAF50", color="white", border="none", cursor="pointer")}>Sign Up</button>
        </form>

        {user_id is not None and <div>
            <button onClick={handle_logout} style={dict(padding="10px 20px", backgroundColor="#ff6b6b", color="white", border="none", cursor="pointer", marginBottom="20px")}>Logout</button>

            <form onSubmit={handle_add_note} style={dict(backgroundColor="#f5f5f5", padding="15px", borderRadius="4px")}>
                <h3>Add Note</h3>
                <input type="text" placeholder="Title" value={edit_title}
                    onChange={lambda (e: ChangeEvent) { edit_title = e.target.value; }}
                    style={dict(width="100%", padding="8px", marginBottom="10px", boxSizing="border-box")}/>
                <textarea placeholder="Note text" value={edit_text}
                    onChange={lambda (e: ChangeEvent) { edit_text = e.target.value; }}
                    style={dict(width="100%", padding="8px", marginBottom="10px", boxSizing="border-box", minHeight="100px")}/>
                <button type="submit" style={dict(padding="10px 20px", backgroundColor="#4CAF50", color="white", border="none", cursor="pointer")}>Save Note</button>
            </form>
        </div>}
    </div>
}
