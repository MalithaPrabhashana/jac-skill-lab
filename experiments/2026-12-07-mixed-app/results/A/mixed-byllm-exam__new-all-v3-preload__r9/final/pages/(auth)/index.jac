import from "@jac/runtime" { Link }
import from store { Message, add_message, list_messages, remove_message }

def:pub Inbox -> JsxPage {
    has messages: list[Message] = [],
        text: str = "",
        error: str = "",
        loading: bool = False;

    async def load {
        messages = await list_messages();
    }

    async def add_new(e: FormEvent) {
        e.preventDefault();
        if loading { return; }

        loading = True;
        made: Message | None = None;
        made = await add_message(text);
        loading = False;

        if made is None {
            error = "Message must not be empty";
            return;
        }

        error = "";
        text = "";
        await load();
    }

    async def remove_msg(id: str) {
        await remove_message(id);
        await load();
    }

    <div>
        <h1>Team Inbox</h1>

        <form onSubmit={add_new} style={dict(marginBottom="30px", padding="20px", border="1px solid #ddd", borderRadius="8px")}>
            <h2 style={dict(marginTop="0")}>Add Customer Message</h2>
            <textarea
                placeholder="Paste customer message here..."
                value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={dict(width="100%", height="100px", padding="10px", marginBottom="10px", boxSizing="border-box", fontFamily="monospace")}
            />
            <button type="submit" disabled={loading} style={dict(padding="10px 20px", cursor={loading and "not-allowed" or "pointer"})}>
                {loading and "Analyzing..." or "Add & Analyze"}
            </button>
            {error and <p style={dict(color="red")}>{error}</p>}
        </form>

        <h2>Messages</h2>
        {len(messages) == 0 and <p style={dict(color="#999")}>No messages yet</p>}

        <ul style={dict(listStyle="none", padding="0")}>
            {[
                <li key={jid(m)} style={dict(marginBottom="15px", padding="15px", border="1px solid #eee", borderRadius="8px", backgroundColor="#fafafa")}>
                    <div style={dict(display="flex", justifyContent="space-between", alignItems="start")}>
                        <div style={dict(flex="1")}>
                            <h3 style={dict(marginTop="0", marginBottom="8px")}>
                                <Link to={"/messages/" + jid(m)} style={dict(color="#0066cc", textDecoration="none")}>
                                    {m.title}
                                </Link>
                            </h3>
                            <ul style={dict(marginTop="5px", marginBottom="10px", fontSize="14px", color="#666", lineHeight="1.5", paddingLeft="20px")}>
                                {[<li key={p} style={dict(marginBottom="3px")}>{p}</li> for p in m.key_points]}
                            </ul>
                            <div style={dict(display="flex", gap="10px", alignItems="center")}>
                                <span style={dict(padding="4px 8px", borderRadius="4px", fontSize="12px", fontWeight="bold",
                                    backgroundColor={m.sentiment == "POSITIVE" and "#d4edda" or m.sentiment == "NEGATIVE" and "#f8d7da" or "#e2e3e5"},
                                    color={m.sentiment == "POSITIVE" and "#155724" or m.sentiment == "NEGATIVE" and "#721c24" or "#383d41"}
                                )}>
                                    {m.sentiment}
                                </span>
                            </div>
                        </div>
                        <button
                            onClick={lambda { remove_msg(jid(m)); }}
                            style={dict(padding="5px 10px", cursor="pointer", marginLeft="10px")}
                        >
                            Delete
                        </button>
                    </div>
                </li>
                for m in messages
            ]}
        </ul>
    </div>
}
