import from "@jac/runtime" { Link, useNavigate }
import from store { Chat, create_chat, list_chats }

def:pub HomePage -> JsxPage {
    has chats: list[Chat] = [],
        question: str = "",
        error: str = "",
        isLoading: bool = False;

    nav = useNavigate();

    can with entry {
        load();
    }

    async def load {
        chats = await list_chats();
    }

    async def handleCreate {
        if not question.strip() {
            return;
        }
        isLoading = True;
        error = "";
        made: Chat | None = None;
        made = await create_chat(question);
        if made is None {
            error = "Failed to create chat";
            isLoading = False;
            return;
        }
        nav("/chat/" + jid(made));
    }

    <div>
        <h1>Study Helper</h1>
        <div style={{"marginBottom": "2rem", "padding": "1.5rem", "backgroundColor": "#f8f9fa", "borderRadius": "8px"}}>
            <textarea placeholder="Ask any question..." value={question}
                onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                onKeyDown={lambda (e: KeyboardEvent) {
                    if e.ctrlKey and e.key == "Enter" {
                        handleCreate();
                    }
                }}
                style={{"width": "100%", "minHeight": "80px", "padding": "0.75rem", "boxSizing": "border-box", "fontFamily": "inherit", "fontSize": "1rem", "border": "1px solid #dee2e6", "borderRadius": "4px", "resize": "vertical"}}/>
            <div style={{"marginTop": "1rem", "display": "flex", "gap": "0.5rem"}}>
                <button onClick={lambda { handleCreate(); }} disabled={isLoading or not question.strip()}
                    style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "fontSize": "1rem", "fontWeight": "500", "cursor": "pointer", "opacity": not (isLoading or not question.strip()) and "1" or "0.6"}}>
                    {isLoading and "Creating..."}
                    {not isLoading and "Ask"}
                </button>
                <span style={{"fontSize": "0.9rem", "color": "#6c757d", "alignSelf": "center"}}>or press Ctrl+Enter</span>
            </div>
        </div>

        {error and <div style={{"padding": "1rem", "backgroundColor": "#f8d7da", "color": "#721c24", "borderRadius": "4px", "marginBottom": "1rem"}}>{error}</div>}

        {len(chats) > 0 and <div>
            <h2>Previous Questions</h2>
            <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                {[
                    <li key={jid(c)} style={{"marginBottom": "0.75rem", "padding": "1rem", "backgroundColor": "#f9f9f9", "border": "1px solid #dee2e6", "borderRadius": "6px", "borderLeft": "4px solid #007bff"}}>
                        <Link to={"/chat/" + jid(c)} style={{"textDecoration": "none", "color": "#007bff", "fontWeight": "500", "display": "block", "marginBottom": "0.5rem"}}>
                            {c.question}
                        </Link>
                        {c.answer and <p style={{"fontSize": "0.9rem", "color": "#666", "margin": "0", "lineHeight": "1.5"}}>
                            {c.answer[0:150]}{len(c.answer) > 150 and "..."}
                        </p>}
                        {not c.answer and <p style={{"fontSize": "0.9rem", "color": "#999", "margin": "0", "fontStyle": "italic"}}>No answer yet</p>}
                    </li>
                    for c in chats
                ]}
            </ul>
        </div>}

        {len(chats) == 0 and not error and <p style={{"color": "#999", "textAlign": "center", "padding": "2rem"}}>No questions yet. Ask one above!</p>}
    </div>
}
