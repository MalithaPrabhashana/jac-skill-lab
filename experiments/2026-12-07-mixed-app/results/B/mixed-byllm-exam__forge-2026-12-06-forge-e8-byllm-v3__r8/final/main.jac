import from store { Message, add_message, get_messages, hand_off_message }
import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }

def:pub app -> JsxElement {
    has loggedIn: bool = False,
        username: str = "",
        password: str = "",
        messages: list[Message] = [],
        text_input: str = "",
        handoff_username: str = "",
        selected_message_id: str = "",
        error: str = "";

    can with entry { loggedIn = jacIsLoggedIn(); }

    async def load_messages {
        if username != "" {
            messages = await get_messages(username);
        }
    }

    async def handle_login {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        loggedIn = True;
        error = "";
        password = "";
        await load_messages();
    }

    async def handle_signup {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await handle_login();
    }

    async def add_new_message(e: FormEvent) {
        e.preventDefault();
        made: Message | None = None;
        made = await add_message(text_input, username);
        if made is None {
            error = "Message not added";
            return;
        }
        error = "";
        text_input = "";
        await load_messages();
    }

    async def handoff_message {
        ok: bool = False;
        ok = await hand_off_message(selected_message_id, handoff_username);
        if not ok {
            error = "Hand-off failed";
            return;
        }
        error = "";
        handoff_username = "";
        selected_message_id = "";
        await load_messages();
    }

    async def logout {
        jacLogout();
        loggedIn = False;
        username = "";
        messages = [];
        error = "";
    }

    <div style={{ padding: "20px", fontFamily: "Arial, sans-serif", maxWidth: "1400px", margin: "0 auto" }}>
        {not loggedIn and <div style={{ maxWidth: "500px", margin: "50px auto" }}>
            <h1>Customer Message Inbox</h1>
            <p style={{ color: "#666" }}>Sign up or log in to manage customer messages</p>
            <div style={{ border: "1px solid #ddd", padding: "20px", borderRadius: "8px", backgroundColor: "#f9f9f9" }}>
                <div style={{ marginBottom: "15px" }}>
                    <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Username</label>
                    <input
                        placeholder="Enter username"
                        value={username}
                        onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                        style={{ width: "100%", padding: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "4px" }}
                    />
                </div>
                <div style={{ marginBottom: "20px" }}>
                    <label style={{ display: "block", marginBottom: "5px", fontWeight: "bold" }}>Password</label>
                    <input
                        placeholder="Enter password"
                        type="password"
                        value={password}
                        onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
                        style={{ width: "100%", padding: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "4px" }}
                    />
                </div>
                <div style={{ display: "flex", gap: "10px" }}>
                    <button
                        onClick={lambda { handle_signup(); }}
                        style={{ flex: 1, padding: "10px", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
                    >
                        Sign Up
                    </button>
                    <button
                        onClick={lambda { handle_login(); }}
                        style={{ flex: 1, padding: "10px", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
                    >
                        Log In
                    </button>
                </div>
            </div>
            {error and <p style={{ marginTop: "20px", padding: "10px", backgroundColor: "#ffebee", color: "#c62828", borderRadius: "4px" }}>{error}</p>}
        </div>}

        {loggedIn and <div>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "30px", borderBottom: "2px solid #eee", paddingBottom: "15px" }}>
                <div>
                    <h1 style={{ margin: "0 0 5px 0" }}>Customer Message Inbox</h1>
                    <p style={{ margin: "0", color: "#666", fontSize: "0.9em" }}>Logged in as: <strong>{username}</strong></p>
                </div>
                <button
                    onClick={lambda { logout(); }}
                    style={{ padding: "8px 16px", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
                >
                    Log Out
                </button>
            </div>

            <div style={{ marginBottom: "30px" }}>
                <h2>Add New Message</h2>
                <form onSubmit={add_new_message}>
                    <textarea
                        placeholder="Paste customer message here..."
                        value={text_input}
                        onChange={lambda (e: ChangeEvent) { text_input = e.target.value; }}
                        style={{ width: "100%", padding: "12px", minHeight: "120px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "4px", fontFamily: "Arial, sans-serif", fontSize: "1em", marginBottom: "10px" }}
                    />
                    <button
                        type="submit"
                        style={{ padding: "10px 20px", backgroundColor: "#2196F3", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold", fontSize: "1em" }}
                    >
                        Add Message
                    </button>
                </form>
                {error and <p style={{ marginTop: "10px", padding: "10px", backgroundColor: "#ffebee", color: "#c62828", borderRadius: "4px" }}>{error}</p>}
            </div>

            <div style={{ display: "flex", gap: "20px" }}>
                <div style={{ flex: 1 }}>
                    <h2>Messages ({len(messages)})</h2>
                    {len(messages) == 0 and <p style={{ color: "#999" }}>No messages yet. Add one above!</p>}
                    <div>
                        {[
                            <div
                                key={jid(m)}
                                onClick={lambda { selected_message_id = jid(m); }}
                                style={{
                                    cursor: "pointer",
                                    padding: "15px",
                                    border: "2px solid #ddd",
                                    marginBottom: "12px",
                                    backgroundColor: "#fafafa",
                                    borderRadius: "4px"
                                }}
                            >
                                <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start", marginBottom: "10px" }}>
                                    <div>
                                        <h3 style={{ margin: "0 0 5px 0", color: "#1a1a1a" }}>{m.title}</h3>
                                        <p style={{ margin: "0", fontSize: "0.85em", color: "#666" }}>
                                            From: <strong>{m.owner}</strong>
                                            {m.recipient and <span> → To: <strong>{m.recipient}</strong></span>}
                                        </p>
                                    </div>
                                    <span style={{
                                        padding: "4px 8px",
                                        borderRadius: "12px",
                                        fontSize: "0.8em",
                                        fontWeight: "bold",
                                        backgroundColor: "#e0e0e0",
                                        color: "#424242"
                                    }}>
                                        {m.tone}
                                    </span>
                                </div>
                                <div style={{ marginTop: "10px", paddingTop: "10px", borderTop: "1px solid #e0e0e0" }}>
                                    <p style={{ fontSize: "0.9em", margin: "0 0 8px 0", fontWeight: "bold", color: "#666" }}>Key points:</p>
                                    <ul style={{ margin: "0", paddingLeft: "20px" }}>
                                        {[<li key={b} style={{ fontSize: "0.9em", marginBottom: "4px", color: "#333" }}>{b}</li> for b in m.bullets]}
                                    </ul>
                                </div>
                            </div>
                            for m in messages
                        ]}
                    </div>
                </div>

                {selected_message_id and <div style={{ width: "280px" }}>
                    <div style={{ position: "sticky", top: "20px", padding: "15px", backgroundColor: "#f5f5f5", borderRadius: "4px", border: "1px solid #ddd" }}>
                        <h3 style={{ margin: "0 0 15px 0" }}>Hand Off Message</h3>
                        <p style={{ fontSize: "0.9em", color: "#666", marginBottom: "10px" }}>Enter the username of a teammate to hand off this message.</p>
                        <input
                            placeholder="Teammate username"
                            value={handoff_username}
                            onChange={lambda (e: ChangeEvent) { handoff_username = e.target.value; }}
                            style={{ width: "100%", padding: "10px", boxSizing: "border-box", border: "1px solid #ccc", borderRadius: "4px", marginBottom: "10px" }}
                        />
                        <button
                            onClick={lambda { handoff_message(); }}
                            style={{ width: "100%", padding: "10px", backgroundColor: "#FF9800", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontWeight: "bold" }}
                        >
                            Hand Off
                        </button>
                    </div>
                </div>}
            </div>
        </div>}
    </div>
}
