import from store {
    User, Note, register, login, add_note, get_user_notes,
    update_note, toggle_favorite, delete_note, find_note_by_id, get_or_create_user_root
}

def:pub app -> JsxElement {
    has current_user: User | None = None,
        notes: list[Note] = [],
        auth_mode: str = "login",
        auth_username: str = "",
        auth_password: str = "",
        auth_error: str = "",
        new_title: str = "",
        new_text: str = "";

    async def handle_login(e: FormEvent) {
        e.preventDefault();
        user: User | None = await login(auth_username, auth_password);
        if user is None {
            auth_error = "Invalid username or password";
            return;
        }
        current_user = user;
        notes = await get_user_notes(user);
        auth_username = "";
        auth_password = "";
        auth_error = "";
    }

    async def handle_register(e: FormEvent) {
        e.preventDefault();
        user: User | None = await register(auth_username, auth_password);
        if user is None {
            auth_error = "Username already exists";
            return;
        }
        current_user = user;
        notes = await get_user_notes(user);
        auth_username = "";
        auth_password = "";
        auth_error = "";
    }

    async def handle_add_note(e: FormEvent) {
        e.preventDefault();
        if current_user is not None {
            await add_note(current_user, new_title, new_text);
            notes = await get_user_notes(current_user);
            new_title = "";
            new_text = "";
        }
    }

    async def handle_delete(note_id: str) {
        if current_user is not None {
            found = await find_note_by_id(current_user, note_id);
            if found is not None {
                await delete_note(found);
                notes = await get_user_notes(current_user);
            }
        }
    }

    async def handle_toggle_favorite(note_id: str) {
        if current_user is not None {
            found = await find_note_by_id(current_user, note_id);
            if found is not None {
                await toggle_favorite(found);
                notes = await get_user_notes(current_user);
            }
        }
    }

    def handle_logout {
        current_user = None;
        notes = [];
    }

    if current_user is None {
        return <div style={dict(maxWidth="400px", margin="50px auto", fontFamily="sans-serif", padding="20px")}>
            <h1>Keep Notes</h1>
            <div style={dict(marginBottom="20px")}>
                <button onClick={lambda { auth_mode = "login"; auth_error = ""; }} style={dict(padding="10px 20px", marginRight="10px")}>Login</button>
                <button onClick={lambda { auth_mode = "register"; auth_error = ""; }} style={dict(padding="10px 20px")}>Sign Up</button>
            </div>
            {auth_mode == "login" if
                <form onSubmit={handle_login} style={dict(display="flex", flexDirection="column", gap="10px")}>
                    <input type="text" placeholder="Username" value={auth_username}
                        onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }} />
                    <input type="password" placeholder="Password" value={auth_password}
                        onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }} />
                    {auth_error and <p style={dict(color="red")}>{auth_error}</p>}
                    <button type="submit">Login</button>
                </form>
            else
                <form onSubmit={handle_register} style={dict(display="flex", flexDirection="column", gap="10px")}>
                    <input type="text" placeholder="Username" value={auth_username}
                        onChange={lambda (e: ChangeEvent) { auth_username = e.target.value; }} />
                    <input type="password" placeholder="Password" value={auth_password}
                        onChange={lambda (e: ChangeEvent) { auth_password = e.target.value; }} />
                    {auth_error and <p style={dict(color="red")}>{auth_error}</p>}
                    <button type="submit">Sign Up</button>
                </form>
            }
        </div>;
    }

    return <div style={dict(maxWidth="900px", margin="20px auto", fontFamily="sans-serif", padding="20px")}>
        <div style={dict(display="flex", justifyContent="space-between", alignItems="center", marginBottom="30px")}>
            <h1>Keep Notes</h1>
            <div>
                <span style={dict(marginRight="20px")}>Welcome, {current_user.username}!</span>
                <button onClick={handle_logout} style={dict(padding="8px 16px", backgroundColor="#dc3545", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                    Logout
                </button>
            </div>
        </div>

        <div style={dict(backgroundColor="#f8f9fa", padding="20px", borderRadius="8px", marginBottom="30px")}>
            <h2 style={dict(marginTop="0")}>New Note</h2>
            <form onSubmit={handle_add_note}>
                <input type="text" placeholder="Title" value={new_title}
                    onChange={lambda (e: ChangeEvent) { new_title = e.target.value; }}
                    style={dict(width="100%", padding="10px", boxSizing="border-box", marginBottom="10px")} />
                <textarea placeholder="Text" value={new_text}
                    onChange={lambda (e: ChangeEvent) { new_text = e.target.value; }}
                    style={dict(width="100%", padding="10px", boxSizing="border-box", minHeight="80px", marginBottom="10px")} />
                <button type="submit" style={dict(padding="10px 20px", backgroundColor="#28a745", color="white", border="none", borderRadius="4px", cursor="pointer")}>
                    Add
                </button>
            </form>
        </div>

        <h2>Your Notes</h2>
        {len(notes) == 0 and <p style={dict(color="#999")}>No notes yet.</p>}
        {[
            <div key={jid(n)} style={dict(backgroundColor="white", border="1px solid #ddd", borderRadius="4px", padding="15px", marginBottom="15px")}>
                <h3 style={dict(margin="0 0 8px 0")}>{n.title} {n.is_favorite and "⭐"}</h3>
                <p style={dict(margin="0 0 10px 0", whiteSpace="pre-wrap")}>{n.text}</p>
                <div style={dict(display="flex", gap="8px")}>
                    {n.is_favorite if
                        <button onClick={lambda { handle_toggle_favorite(jid(n)); }} style={dict(padding="4px 8px", backgroundColor="#ffc107", border="none", borderRadius="3px", cursor="pointer", fontSize="12px")}>
                            Unfavorite
                        </button>
                    else
                        <button onClick={lambda { handle_toggle_favorite(jid(n)); }} style={dict(padding="4px 8px", backgroundColor="#ddd", border="none", borderRadius="3px", cursor="pointer", fontSize="12px")}>
                            Favorite
                        </button>
                    }
                    <button onClick={lambda { handle_delete(jid(n)); }} style={dict(padding="4px 8px", backgroundColor="#dc3545", color="white", border="none", borderRadius="3px", cursor="pointer", fontSize="12px")}>
                        Delete
                    </button>
                </div>
            </div>
            for n in notes
        ]}
    </div>;
}
