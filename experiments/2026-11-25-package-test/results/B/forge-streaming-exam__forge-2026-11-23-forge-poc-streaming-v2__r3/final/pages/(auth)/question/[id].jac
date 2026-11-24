import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Question, get_question, save_answer }

def:pub QuestionPage -> JsxPage {
    has question: Question | None = None,
        answer: str = "",
        isStreaming: bool = False,
        error: str = "",
        shouldStop: bool = False;

    params = useParams();
    questionId: str = params["id"];
    nav = useNavigate();

    can with [questionId] entry { load(); }

    async def load {
        question = await get_question(questionId);
        if question is None { nav("/"); }
        else {
            answer = question.answer_text if question.answer_text else "";
        }
    }

    async def startStreaming {
        if isStreaming or question is None { return; }
        isStreaming = True;
        answer = "";
        error = "";
        shouldStop = False;

        await doStream();
    }

    async def doStream {
        q_text = question.text if question else "";

        resp = await fetch("/function/ask_streaming", {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify({"question_id": questionId, "question_text": q_text})
        });

        if not resp.ok {
            error = "Failed to get answer";
            isStreaming = False;
            return;
        }

        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer: str = "";

        while True {
            if shouldStop { break; }
            result = await reader.read();
            if result.done { break; }
            chunk = decoder.decode(result.value, {"stream": True});
            buffer += chunk;

            lines = buffer.split("\n");
            for i in range(len(lines) - 1) {
                line = lines[i];
                if line.startswith("data: ") {
                    data = line[6:];
                    if data and data != "{}" {
                        parsed: any = JSON.parse(data);
                        if isinstance(parsed, str) {
                            answer += parsed;
                        }
                    }
                }
            }
            buffer = lines[len(lines) - 1];
        }

        isStreaming = False;
        if answer.strip() {
            await save_answer(questionId, answer);
        }
    }

    def stopStreaming {
        shouldStop = True;
        isStreaming = False;
    }

    <div>
        {question and <>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc", "marginBottom": "1rem", "display": "inline-block"}}>Back to Questions</Link>

            <div style={{"backgroundColor": "#f0f7ff", "padding": "2rem", "borderRadius": "8px", "marginBottom": "2rem", "borderLeft": "4px solid #0066cc"}}>
                <h2 style={{"margin": "0 0 1rem 0"}}>{question.text}</h2>
            </div>

            {error and <p style={{"color": "red", "marginBottom": "1rem"}}>{error}</p>}

            <div style={{"marginBottom": "2rem"}}>
                {not answer and not isStreaming and <button onClick={lambda { startStreaming(); }}
                    style={{"padding": "0.75rem 2rem", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "fontSize": "1rem"}}>
                    Get Answer
                </button>}

                {isStreaming and <button onClick={lambda { stopStreaming(); }}
                    style={{"padding": "0.75rem 2rem", "backgroundColor": "#cc6600", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold", "fontSize": "1rem"}}>
                    Stop
                </button>}
            </div>

            {(answer or isStreaming) and <div style={{"backgroundColor": "#fafafa", "padding": "2rem", "borderRadius": "8px", "lineHeight": "1.6", "minHeight": "200px", "borderLeft": "4px solid #666"}}>
                <div style={{"whiteSpace": "pre-wrap", "wordWrap": "break-word"}}>
                    {answer}
                    {isStreaming and <span>...</span>}
                </div>
            </div>}
        </>}
        {not question and <p>Loading...</p>}
    </div>
}
