import from "@jac/runtime" { useLocation }
import from store { Message, SharedMessageRef, add_message, list_my_messages, share_message_with, get_shared_messages_for_user }

def:pub InboxPage -> JsxPage {
    has currentUsername: str = "";
    has messageText: str = "";
    has myMessages: list[dict[str, any]] = [];
    has sharedMessages: list[dict[str, any]] = [];
    has isLoading: bool = False;
    has addError: str = "";
    has isAdding: bool = False;

    loc = useLocation();

    can with [loc.pathname] entry {
        if currentUsername == "" {
            currentUsername = "demo";
        }
        load_all();
    }

    async def load_all {
        isLoading = True;
        await load_messages();
        await load_shared();
        isLoading = False;
    }

    async def load_messages {
        messages: list[Message] = [];
        messages = await list_my_messages();
        myMessages = [dict(
            id=jid(m),
            title=m.title,
            text=m.text,
            key_points=m.key_points,
            tone=m.tone,
            owner_username=currentUsername
        ) for m in messages];
    }

    async def load_shared {
        refs: list[SharedMessageRef] = [];
        refs = await get_shared_messages_for_user(currentUsername);
        sharedMessages = [dict(
            id=ref.message_id,
            title=ref.title,
            text=ref.text,
            key_points=ref.key_points,
            tone=ref.tone,
            sender=ref.sender_username,
            is_shared=True
        ) for ref in refs];
    }

    async def add_message_handler(e: FormEvent) {
        e.preventDefault();
        if not messageText.strip() {
            addError = "Message cannot be empty";
            return;
        }
        isAdding = True;
        addError = "";
        result: Message | None = None;
        result = await add_message(messageText);
        isAdding = False;
        if result is None {
            addError = "Failed to add message";
            return;
        }
        messageText = "";
        await load_all();
    }

    <div style={dict(maxWidth="800px", margin="0 auto")}>
        <div style={dict(backgroundColor="#f9f9f9", padding="20px", borderRadius="5px", marginBottom="30px")}>
            <h3 style={dict(marginTop="0")}>Paste a customer message</h3>
            <form onSubmit={add_message_handler}>
                <textarea placeholder="Paste the customer message here..." value={messageText}
                    onChange={lambda (e: ChangeEvent) { messageText = e.target.value; }}
                    style={dict(width="100%", minHeight="100px", padding="10px", marginBottom="10px", fontSize="14px", fontFamily="system-ui")}/>
                <button type="submit" disabled={isAdding} style={dict(padding="10px 20px", cursor="pointer", backgroundColor="#007bff", color="white", border="none", borderRadius="3px")}>
                    {"Adding..." if isAdding else "Add Message"}
                </button>
            </form>
            {addError and <p style={dict(color="red", marginTop="10px")}>{addError}</p>}
        </div>

        <div>
            <h2>My Messages</h2>
            {len(myMessages) == 0 and <p style={dict(color="#999")}>No messages yet</p>}
            {len(myMessages) > 0 and [<div key={m["id"]} style={dict(border="1px solid #ddd", padding="15px", marginBottom="10px", borderRadius="5px")}>
                <h3 style={dict(margin="0 0 8px 0")}>{m["title"]}</h3>
                <p style={dict(color="#666", fontSize="13px", margin="0 0 8px 0")}>{m["text"]}</p>
                <div style={dict(display="flex", gap="10px", marginBottom="10px")}>
                    <span style={dict(fontSize="12px", padding="4px 8px", backgroundColor="#f0f0f0", borderRadius="3px")}>{m["tone"]}</span>
                </div>
                <div style={dict(fontSize="13px", lineHeight="1.5", marginBottom="10px")}>
                    <strong>Key points:</strong>
                    <ul style={dict(margin="5px 0", paddingLeft="20px")}>
                        {[<li key={str(i)}>{m["key_points"][i]}</li> for i in range(len(m["key_points"]))]}
                    </ul>
                </div>
            </div> for m in myMessages]}
        </div>

        {len(sharedMessages) > 0 and <div style={dict(marginTop="30px")}>
            <h2>Shared with Me</h2>
            {[<div key={ref["id"]} style={dict(border="1px solid #ddd", padding="15px", marginBottom="10px", borderRadius="5px", backgroundColor="#f5f9ff")}>
                <h3 style={dict(margin="0 0 8px 0")}>{ref["title"]}</h3>
                <p style={dict(color="#666", fontSize="13px", margin="0 0 8px 0")}>From: <strong>{ref["sender"]}</strong></p>
                <p style={dict(color="#666", fontSize="13px", margin="0 0 8px 0")}>{ref["text"]}</p>
                <div style={dict(display="flex", gap="10px", marginBottom="10px")}>
                    <span style={dict(fontSize="12px", padding="4px 8px", backgroundColor="#e3f2fd", borderRadius="3px")}>{ref["tone"]}</span>
                </div>
                <div style={dict(fontSize="13px", lineHeight="1.5")}>
                    <strong>Key points:</strong>
                    <ul style={dict(margin="5px 0", paddingLeft="20px")}>
                        {[<li key={str(i)}>{ref["key_points"][i]}</li> for i in range(len(ref["key_points"]))]}
                    </ul>
                </div>
            </div> for ref in sharedMessages]}
        </div>}
    </div>
}
