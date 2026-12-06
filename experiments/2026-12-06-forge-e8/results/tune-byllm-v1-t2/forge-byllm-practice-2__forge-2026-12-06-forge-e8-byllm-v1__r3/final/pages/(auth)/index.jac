import from store { add_message, ListMessages, Message }

def:pub HomePage -> JsxPage {
    has messages: list[Message] = [];
    has text: str = "";
    has error: str = "";
    has loading: bool = False;

    async def load {
        res = root spawn ListMessages();
        messages = res.reports;
    }

    async def addMessage(e: FormEvent) {
        e.preventDefault();
        if not text.strip() {
            error = "Please enter a message";
            return;
        }
        loading = True;
        error = "";
        made: Message | None = None;
        made = await add_message(text);
        if made is None {
            error = "Failed to add message";
            loading = False;
            return;
        }
        text = "";
        loading = False;
        await load();
    }

    <div>
        <h1>Guest Message Triage</h1>
        <p>Test page</p>
    </div>
}
