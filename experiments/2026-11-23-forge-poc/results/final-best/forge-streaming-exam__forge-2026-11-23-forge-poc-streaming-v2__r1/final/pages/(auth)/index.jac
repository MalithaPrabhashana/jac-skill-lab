import from "@jac/runtime" { useNavigate }

type StudySession = {
    id: str,
    question: str,
    answer: str,
    created_at: str
};

def:pub HomePage -> JsxPage {
    has question: str = "";
    has streaming: bool = False;
    has currentAnswer: str = "";
    has currentSessionId: str | None = None;
    has sessions: list[any] = [];
    has selectedSessionId: str | None = None;

    nav = useNavigate();

    async def loadSessions {
        res: any = await ListSessions();
        if res and res.reports {
            sessions = res.reports if res.reports else [];
            sessions.reverse();
        }
    }

    async def askQuestion {
        if question.strip() == "" { return; }

        streaming = True;
        currentAnswer = "";

        q: str = question;
        res: any = await add_session(q);
        currentSessionId = res.id;
        newSession: any = {};
        newSession["id"] = res.id;
        newSession["question"] = q;
        newSession["answer"] = "";
        newSession["created_at"] = "";
        sessions.insert(0, newSession);
        selectedSessionId = currentSessionId;

        try {
            resp: any = await fetch(
                "/function/ask",
                {
                    "method": "POST",
                    "headers": {"Content-Type": "application/json"},
                    "body": JSON.stringify({
                        "session_id": currentSessionId,
                        "question": q
                    })
                }
            );

            text: str = await resp.text();
            currentAnswer = text;
            sessions[0].answer = text;
            await save_answer(currentSessionId, text);
        } except Exception as e {
            currentAnswer = "Error: " + str(e);
        }

        streaming = False;
        question = "";
    }

    async def selectSession(sessionId: str) {
        for s in sessions {
            if s.id == sessionId {
                selectedSessionId = sessionId;
                currentAnswer = s.answer;
                question = s.question;
                break;
            }
        }
    }

    can with [] entry {
        loadSessions();
    }

    <div style={{display: "flex", height: "100vh", backgroundColor: "#fff"}}>
        <aside style={{
            width: "280px",
            backgroundColor: "#ecf0f1",
            borderRight: "1px solid #bdc3c7",
            overflowY: "auto",
            padding: "1rem"
        }}>
            <h2 style={{marginTop: "0", color: "#2c3e50"}}>History</h2>
            <div style={{display: "flex", flexDirection: "column", gap: "0.5rem"}}>
                {len(sessions) == 0 and <p style={{color: "#7f8c8d"}}>No questions yet</p>}
                {len(sessions) > 0 and sessions and <div>
                    {for s in sessions {
                        <button
                            onClick={lambda { selectSession(s.id); }}
                            style={{
                                padding: "0.75rem",
                                backgroundColor: "#fff",
                                color: "#2c3e50",
                                borderRadius: "4px",
                                cursor: "pointer",
                                overflow: "hidden",
                                textOverflow: "ellipsis",
                                whiteSpace: "nowrap",
                                border: "1px solid #ddd",
                                marginBottom: "0.25rem",
                                width: "100%",
                                textAlign: "left"
                            }}
                            title={s.question}
                        >
                            {s.question}
                        </button>
                    }}
                </div>}
            </div>
        </aside>

        <main style={{flex: "1", display: "flex", flexDirection: "column", padding: "2rem"}}>
            <div style={{marginBottom: "2rem"}}>
                <h1 style={{color: "#2c3e50", marginTop: "0"}}>Ask a Question</h1>
                <div style={{display: "flex", gap: "1rem"}}>
                    <textarea
                        value={question}
                        onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                        placeholder="What would you like to know?"
                        disabled={streaming}
                        style={{
                            flex: "1",
                            padding: "1rem",
                            border: "1px solid #bdc3c7",
                            borderRadius: "4px",
                            fontFamily: "inherit",
                            fontSize: "1rem",
                            minHeight: "100px",
                            resize: "vertical"
                        }}
                    />
                    <button
                        onClick={lambda { askQuestion(); }}
                        disabled={streaming or question.strip() == ""}
                        style={{
                            padding: "0.75rem 1.5rem",
                            backgroundColor: "#3498db",
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: "pointer",
                            fontWeight: "bold",
                            height: "fit-content"
                        }}
                    >
                        Ask
                    </button>
                </div>
            </div>

            {currentAnswer and not streaming and <div style={{
                flex: "1",
                backgroundColor: "#f9f9f9",
                padding: "1.5rem",
                borderRadius: "4px",
                border: "1px solid #e0e0e0",
                overflowY: "auto",
                lineHeight: "1.6",
                whiteSpace: "pre-wrap",
                wordWrap: "break-word"
            }}>
                {currentAnswer}
            </div>}

            {not currentAnswer and not streaming and <div style={{
                flex: "1",
                display: "flex",
                alignItems: "center",
                justifyContent: "center",
                color: "#95a5a6"
            }}>
                <p>Ask a question to get started</p>
            </div>}

            {streaming and <div style={{
                flex: "1",
                display: "flex",
                alignItems: "center",
                justifyContent: "center",
                color: "#3498db"
            }}>
                <div style={{textAlign: "center"}}>
                    <div style={{fontSize: "2rem", marginBottom: "1rem"}}>Thinking...</div>
                    <p>Generating answer from Claude...</p>
                </div>
            </div>}
        </main>
    </div>
}
