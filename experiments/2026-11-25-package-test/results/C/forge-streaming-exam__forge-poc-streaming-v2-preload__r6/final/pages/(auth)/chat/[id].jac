import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Chat, get_chat, stream_answer, save_answer }

def:pub ChatPage -> JsxPage {
    has chat: Chat | None = None,
        answer: str = "",
        isStreaming: bool = False,
        isStopped: bool = False,
        error: str = "",
        reader: any = None;

    params = useParams();
    chatId: str = params["id"];
    nav = useNavigate();

    can with [chatId] entry {
        load();
    }

    async def load {
        chat = await get_chat(chatId);
        if chat is not None and chat.answer {
            answer = chat.answer;
        }
    }

    async def fetchStream {
        if chat is None {
            return;
        }

        isStreaming = True;
        isStopped = False;
        answer = "";
        error = "";
        reader = None;

        response: any = None;
        try {
            response = await fetch("/function/stream_answer", {
                "method": "POST",
                "headers": {"Content-Type": "application/json"},
                "body": JSON.stringify({"chat_id": chatId, "question": chat.question})
            });
        } except ex {
            error = "Error: " + str(ex);
            isStreaming = False;
            return;
        }

        if not response.ok {
            error = "Failed to get answer (status: " + str(response.status) + ")";
            isStreaming = False;
            return;
        }

        decoder: any = TextDecoder();
        reader = response.body.getReader();

        await processStream(decoder);
    }

    async def processStream(decoder: any) {
        buffer: str = "";

        while isStreaming and not isStopped {
            if reader is None {
                break;
            }

            result: any = None;
            try {
                result = await reader.read();
            } except ex {
                if not isStopped {
                    error = "Stream error: " + str(ex);
                }
                break;
            }

            if result["done"] {
                isStreaming = False;
                await save_answer(chatId, answer);
                break;
            }

            chunk: str = "";
            try {
                chunk = decoder.decode(result["value"], {"stream": True});
            } except ex {
                continue;
            }

            buffer = buffer + chunk;
            lines: list[str] = buffer.split("\n");

            for i in range(len(lines) - 1) {
                line: str = lines[i];
                if line.startswith("event:") {
                    if line.startswith("event: end") {
                        isStreaming = False;
                        await save_answer(chatId, answer);
                        return;
                    }
                } elif line.startswith("data: ") {
                    dataStr: str = line[6:];
                    if dataStr == "{}" {
                        continue;
                    }
                    try {
                        parsed: any = JSON.parse(dataStr);
                        answer = answer + str(parsed);
                    } except ex {
                        continue;
                    }
                }
            }

            buffer = lines[len(lines) - 1];
        }

        isStreaming = False;
        if isStopped and answer {
            await save_answer(chatId, answer);
        }
    }

    def handleStop {
        isStopped = True;
        isStreaming = False;
        if reader is not None {
            try {
                reader.cancel();
            } except ex {
                # ignore cancel errors
                ;
            }
        }
    }

    <div>
        <Link to="/" style={{"color": "#007bff", "textDecoration": "none", "marginBottom": "1rem", "display": "inline-block"}}>← Back to Questions</Link>

        {chat and <div>
            <div style={{"marginBottom": "2rem", "padding": "1.5rem", "backgroundColor": "#f8f9fa", "borderRadius": "8px"}}>
                <h2 style={{"marginTop": "0"}}>{chat.question}</h2>
                {not answer and not isStreaming and <div style={{"display": "flex", "gap": "0.5rem"}}>
                    <button onClick={lambda { fetchStream(); }} disabled={isStreaming}
                        style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "500"}}>
                        Get Answer
                    </button>
                </div>}
            </div>

            {error and <div style={{"padding": "1rem", "backgroundColor": "#f8d7da", "color": "#721c24", "borderRadius": "4px", "marginBottom": "1rem"}}>{error}</div>}

            {(answer or isStreaming) and <div style={{"padding": "1.5rem", "backgroundColor": "#fff", "border": "1px solid #dee2e6", "borderRadius": "8px", "minHeight": "100px"}}>
                <div style={{"fontSize": "1rem", "lineHeight": "1.6", "whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>
                    {answer}
                    {isStreaming and <span style={{"display": "inline-block", "marginLeft": "4px"}}>▌</span>}
                </div>
                <div style={{"marginTop": "1rem", "display": "flex", "gap": "0.5rem"}}>
                    {isStreaming and <button onClick={lambda { handleStop(); }}
                        style={{"padding": "0.5rem 1rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Stop
                    </button>}
                    {not isStreaming and answer and <button onClick={lambda { answer = ""; }}
                        style={{"padding": "0.5rem 1rem", "backgroundColor": "#6c757d", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                        Ask Again
                    </button>}
                </div>
            </div>}
        </div>}

        {not chat and <div style={{"color": "#999", "textAlign": "center", "padding": "2rem"}}>Chat not found</div>}
    </div>
}
