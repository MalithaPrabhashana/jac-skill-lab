import from store { Message, add_message, list_messages, remove_message }

def:pub HomePage -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    can with entry {
        load();
    }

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
        made: Message | None = None;
        made = await add_message(text);
        loading = False;
        if made is None {
            error = "Could not process message";
            return;
        }
        text = "";
        await load();
    }

    async def deleteMsg(id: str) {
        await remove_message(id);
        await load();
    }

    <>
        <style>{"""
        .app-container { display: flex; flex-direction: column; gap: 2rem; }
        section h2 { margin-top: 0; }
        .input-form { display: flex; flex-direction: column; gap: 1rem; }
        .input-form textarea { padding: 0.75rem; border: 1px solid #ccc; border-radius: 4px; font-size: 0.95rem; font-family: monospace; min-height: 120px; max-height: 300px; resize: vertical; }
        .input-form button { padding: 0.75rem 1.5rem; background-color: #2c3e50; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 1rem; font-weight: bold; }
        .input-form button:disabled { opacity: 0.5; cursor: default; }
        .error { color: #d32f2f; background-color: #ffebee; padding: 0.75rem; border-radius: 4px; }
        .empty-message { color: #999; }
        .message-list { display: flex; flex-direction: column; gap: 1rem; }
        .message-card { border: 1px solid #ddd; border-radius: 4px; padding: 1rem; background-color: #f9f9f9; }
        .message-header { display: flex; justify-content: space-between; align-items: start; gap: 1rem; }
        .message-content { flex: 1; }
        .message-title { margin: 0 0 0.5rem 0; font-size: 1rem; }
        .sentiment-badge { display: inline-block; padding: 0.25rem 0.75rem; color: white; border-radius: 20px; font-size: 0.85rem; font-weight: bold; margin-bottom: 0.75rem; }
        .sentiment-positive { background-color: #4caf50; }
        .sentiment-negative { background-color: #f44336; }
        .sentiment-neutral { background-color: #2196f3; }
        .message-bullets { margin-top: 0.5rem; padding-left: 1.25rem; font-size: 0.9rem; color: #333; }
        .delete-btn { padding: 0.5rem 0.75rem; background-color: #f44336; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 0.85rem; }
        .message-details { margin-top: 0.75rem; font-size: 0.85rem; color: #666; }
        .message-details summary { cursor: pointer; }
        .message-details p { margin-top: 0.5rem; padding: 0.5rem; background-color: white; border-radius: 4px; white-space: pre-wrap; word-wrap: break-word; }
        """}</style>
        <div class="app-container">
            <section>
                <h2>Paste Guest Message</h2>
                <form class="input-form" onSubmit={add}>
                    <textarea
                        placeholder="Paste the full guest message here..."
                        value={text}
                        onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                    />
                    <button type="submit" disabled={loading}>
                        {loading if "Analyzing..." else "Analyze"}
                    </button>
                </form>
                {error and <p class="error">{error}</p>}
            </section>

            <section>
                <h2>Message Log ({len(messages)} total)</h2>
                {len(messages) == 0 and <p class="empty-message">No messages yet. Paste one above to get started.</p>}
                <div class="message-list">
                    {[
                        <div key={jid(m)} class="message-card">
                            <div class="message-header">
                                <div class="message-content">
                                    <h3 class="message-title">{m.title}</h3>
                                    <span class={"sentiment-badge sentiment-" + m.sentiment}>
                                        {m.sentiment.upper()}
                                    </span>
                                    <ul class="message-bullets">
                                        {[<li key={p}>{p}</li> for p in m.bullets]}
                                    </ul>
                                </div>
                                <button class="delete-btn" onClick={lambda { deleteMsg(jid(m)); }}>Delete</button>
                            </div>
                            <details class="message-details">
                                <summary>View original</summary>
                                <p>{m.raw_text}</p>
                            </details>
                        </div>
                        for m in messages
                    ]}
                </div>
            </section>
        </div>
    </>
}
