import from "@jac/runtime" { useLocation }
import from store { Question, add_question, list_questions, get_question, save_answer, ask_stream }

def:pub HomePage -> JsxPage {
    has questions: list[Question] = [],
        currentQuestion: Question | None = None,
        input: str = "",
        streaming: bool = False,
        currentAnswer: str = "",
        error: str = "";

    loc = useLocation();

    can with [loc.pathname] entry { load(); }

    async def load {
        questions = await list_questions();
    }

    async def askQuestion(e: FormEvent) {
        e.preventDefault();
        if not input.strip() or streaming {
            return;
        }

        error = "";
        q: Question | None = None;
        q = await add_question(input);
        if q is None {
            error = "Failed to create question";
            return;
        }

        currentQuestion = q;
        currentAnswer = "";
        input = "";
        await load();

        await startStreaming(jid(q));
    }

    async def startStreaming(questionId: str) {
        streaming = True;

        req_body = JSON.stringify({ "question_id": questionId });
        resp = await fetch("/function/ask_stream", {
            "method": "POST",
            "headers": { "Content-Type": "application/json" },
            "body": req_body
        });

        if not resp.ok {
            error = "Failed to get answer";
            streaming = False;
            return;
        }

        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer: str = "";
        accumulated: str = "";

        while streaming {
            read_result = await reader.read();
            if read_result.done {
                break;
            }

            chunk_bytes = read_result.value;
            chunk = decoder.decode(chunk_bytes, {"stream": True});
            buffer = buffer + chunk;

            lines = buffer.split("\n");
            for i in range(len(lines) - 1) {
                line = lines[i];
                if line.startswith("data: ") {
                    dataStr = line[6:];
                    if dataStr and dataStr != "{}" {
                        accumulated = accumulated + dataStr;
                        currentAnswer = accumulated;
                    }
                }
            }
            buffer = lines[-1];
        }

        streaming = False;
        if currentQuestion is not None {
            await save_answer(jid(currentQuestion), currentAnswer);
            await load();
        }
    }

    async def stopStreaming {
        streaming = False;
        if currentQuestion is not None {
            await save_answer(jid(currentQuestion), currentAnswer);
            await load();
        }
    }

    async def viewQuestion(q: Question) {
        currentQuestion = q;
        currentAnswer = q.answer;
        streaming = False;
    }

    <div style={{ display: "flex", height: "100vh" }}>
        <div style={{ width: "250px", backgroundColor: "#f9f9f9", borderRight: "1px solid #ddd", overflowY: "auto" }}>
            <div style={{ padding: "1rem" }}>
                <h3 style={{ marginTop: 0 }}>History</h3>
                {len(questions) == 0 and <p style={{ color: "#999", fontSize: "0.9rem" }}>No questions yet</p>}
                <div style={{ display: "flex", flexDirection: "column", gap: "0.5rem" }}>
                    {[
                        <button
                            key={jid(q)}
                            onClick={lambda { viewQuestion(q); }}
                            style={{
                                padding: "0.75rem",
                                backgroundColor: (currentQuestion and jid(currentQuestion) == jid(q)) and "#e0e0e0" or "transparent",
                                border: "1px solid #ddd",
                                borderRadius: "4px",
                                cursor: "pointer",
                                textAlign: "left",
                                fontSize: "0.85rem",
                                overflow: "hidden",
                                textOverflow: "ellipsis",
                                whiteSpace: "nowrap"
                            }}
                        >
                            {q.question_text}
                        </button>
                        for q in questions
                    ]}
                </div>
            </div>
        </div>

        <div style={{ flex: 1, display: "flex", flexDirection: "column", padding: "2rem" }}>
            <div style={{ flex: 1, overflowY: "auto", marginBottom: "1rem" }}>
                {currentQuestion and <div>
                    <h2>{currentQuestion.question_text}</h2>
                    <div style={{ backgroundColor: "#f5f5f5", padding: "1rem", borderRadius: "4px", whiteSpace: "preWrap", lineHeight: 1.5 }}>
                        {currentAnswer or (streaming and "Thinking..." or "No answer yet")}
                    </div>
                </div>}
                {not currentQuestion and <div style={{ textAlign: "center", color: "#999" }}>
                    <p>Ask a question to get started</p>
                </div>}
            </div>

            {error and <div style={{ padding: "1rem", backgroundColor: "#ffebee", color: "#c62828", borderRadius: "4px", marginBottom: "1rem" }}>
                {error}
            </div>}

            <form onSubmit={askQuestion}>
                <div style={{ display: "flex", gap: "0.5rem" }}>
                    <input
                        type="text"
                        placeholder="Ask anything..."
                        value={input}
                        onChange={lambda (e: ChangeEvent) { input = e.target.value; }}
                        disabled={streaming}
                        style={{
                            flex: 1,
                            padding: "0.75rem",
                            border: "1px solid #ccc",
                            borderRadius: "4px",
                            fontSize: "1rem"
                        }}
                    />
                    {streaming and <button
                        type="button"
                        onClick={lambda { stopStreaming(); }}
                        style={{
                            padding: "0.75rem 1.5rem",
                            backgroundColor: "#f44336",
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: "pointer",
                            fontWeight: "bold"
                        }}
                    >
                        Stop
                    </button>}
                    {not streaming and <button
                        type="submit"
                        disabled={not input.strip()}
                        style={{
                            padding: "0.75rem 1.5rem",
                            backgroundColor: input.strip() and "#4CAF50" or "#ccc",
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: input.strip() and "pointer" or "not-allowed",
                            fontWeight: "bold"
                        }}
                    >
                        Ask
                    </button>}
                </div>
            </form>
        </div>
    </div>
}
