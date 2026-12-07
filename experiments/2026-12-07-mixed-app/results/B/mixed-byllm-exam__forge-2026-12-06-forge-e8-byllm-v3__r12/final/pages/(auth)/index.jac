import from store { Message, add_message, list_messages, hand_off_message }

def:pub Home -> JsxPage {
    has messages: list[Message] = [],
        text: str = "",
        handoff_username: str = "",
        error: str = "",
        success: str = "",
        selected_message_id: str | None = None,
        loading: bool = False;

    can with entry { load(); }

    async def load {
        messages = await list_messages();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please paste a message";
            return;
        }
        loading = True;
        error = "";
        success = "";

        made: Message | None = None;
        made = await add_message(text);

        if made is None {
            error = "Failed to add message";
            loading = False;
            return;
        }

        success = "Message added!";
        text = "";
        loading = False;
        await load();
        setTimeout(lambda { success = ""; }, 3000);
    }

    async def hand_off(msg_id: str, username: str) {
        if not username.strip() {
            error = "Enter a teammate's username";
            return;
        }
        ok: bool = False;
        ok = await hand_off_message(msg_id, username);
        if not ok {
            error = "Failed to hand off message";
            return;
        }
        success = "Message handed off to " + username;
        handoff_username = "";
        selected_message_id = None;
        await load();
        setTimeout(lambda { success = ""; }, 3000);
    }

    async def clear_error {
        error = "";
    }

    <div>
        <div>
            <h2>Add a customer message</h2>
            <form onSubmit={add}>
                <div>
                    <textarea placeholder="Paste the customer message here..." value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                        disabled={loading}/>
                </div>
                <button type="submit" disabled={loading or not text.strip()}>
                    {loading and "Analyzing..."} {not loading and "Save to inbox"}
                </button>
            </form>
        </div>

        {success and <div>
            <span>✓ {success}</span>
            <button onClick={lambda { success = ""; }}>×</button>
        </div>}

        {error and <div>
            <span>⚠️ {error}</span>
            <button onClick={lambda { clear_error(); }}>×</button>
        </div>}

        <h2>Your messages ({len(messages)})</h2>

        {len(messages) == 0 and <div>
            <p>No messages yet</p>
            <p>Paste a customer message above to get started</p>
        </div>}

        {len(messages) > 0 and <div>
            {[
                <div key={jid(m)}>
                    <div>
                        <h3>{m.title}</h3>
                        <span>{m.tone}</span>
                    </div>

                    <div>
                        <p>Key points:</p>
                        <ul>
                            {[<li key={idx}>{m.bullets[idx]}</li> for idx in range(len(m.bullets))]}
                        </ul>
                    </div>

                    {m.handed_to and <div>
                        👋 Handed to: <strong>{m.handed_to}</strong>
                    </div>}

                    {selected_message_id == jid(m) and
                        <div>
                            <div>
                                <label>Hand off to teammate:</label>
                                <input placeholder="Teammate username" value={handoff_username}
                                    onChange={lambda (e: ChangeEvent) { handoff_username = e.target.value; }}/>
                            </div>
                            <div>
                                <button onClick={lambda { hand_off(jid(m), handoff_username); }}>
                                    Hand off
                                </button>
                                <button onClick={lambda { selected_message_id = None; handoff_username = ""; }}>
                                    Cancel
                                </button>
                            </div>
                        </div>
                    }

                    {selected_message_id != jid(m) and not m.handed_to and
                        <div>
                            <button onClick={lambda { selected_message_id = jid(m); handoff_username = ""; }}>
                                Hand off to teammate →
                            </button>
                        </div>
                    }
                </div>
                for m in messages
            ]}
        </div>}
    </div>
}
