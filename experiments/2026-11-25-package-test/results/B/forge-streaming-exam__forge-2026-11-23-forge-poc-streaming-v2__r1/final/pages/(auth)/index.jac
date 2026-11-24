import from "@jac/runtime" { useLocation }

def:pub HomePage -> JsxPage {
    has questions: list[dict[str, any]] = [];
    has currentQuestion: str = "";
    has streaming: bool = False;
    has currentAnswer: str = "";
    has currentQuestionId: str = "";
    has selectedQuestionId: str = "";
    has currentQuestionText: str = "";
    has buttonBgColor: str = "";
    has buttonCursor: str = "";
    has buttonDisabled: bool = False;
    has buttonText: str = "Ask";

    loc = useLocation();

    can with [loc.pathname] entry {
        load_questions();
    }

    can with [streaming, currentQuestion] entry {
        isDisabled: bool = streaming or not currentQuestion.strip();
        if isDisabled {
            buttonBgColor = "#d1d5db";
            buttonCursor = "not-allowed";
            buttonDisabled = True;
        } else {
            buttonBgColor = "#3b82f6";
            buttonCursor = "pointer";
            buttonDisabled = False;
        }
        if streaming {
            buttonText = "Streaming...";
        } else {
            buttonText = "Ask";
        }
    }

    async def load_questions {
        result: any = await get_questions();
        if result {
            questions = result;
        } else {
            questions = [];
        }
    }

    async def ask_question {
        if not currentQuestion.strip() {
            return;
        }

        question_text: str = currentQuestion;
        currentQuestionText = question_text;
        currentQuestion = "";
        currentAnswer = "";
        streaming = True;
        q_id: any = await save_question(question_text);
        if q_id {
            currentQuestionId = q_id;
        } else {
            currentQuestionId = "";
        }

        resp = await fetch("/function/ask_stream", {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify({"question_id": currentQuestionId, "question_text": question_text})
        });

        if not resp.body {
            streaming = False;
            return;
        }

        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer: str = "";

        while True {
            result = await reader.read();
            if result.done {
                break;
            }

            chunk: str = decoder.decode(result.value);
            buffer += chunk;

            lines: list[str] = buffer.split("\n");
            buffer = lines[-1];

            for line in lines[:-1] {
                if line.startswith("event: end") {
                    streaming = False;
                    await save_answer(currentQuestionId, currentAnswer);
                    await load_questions();
                    return;
                }

                if line.startswith("data: ") {
                    data_text: str = line[6:];
                    data = JSON.parse(data_text);
                    if isinstance(data, str) {
                        currentAnswer += data;
                    }
                }
            }
        }

        streaming = False;
        if currentAnswer {
            await save_answer(currentQuestionId, currentAnswer);
            await load_questions();
        }
    }

    async def stop_streaming {
        streaming = False;
        if currentQuestionId and currentAnswer {
            await save_answer(currentQuestionId, currentAnswer);
            await load_questions();
        }
    }

    async def select_question(q_id: str) {
        if selectedQuestionId == q_id {
            selectedQuestionId = "";
        } else {
            selectedQuestionId = q_id;
        }
    }

    def render_question_items -> list[JsxElement] {
        items: list[JsxElement] = [];
        for q in questions {
            isSelected: bool = selectedQuestionId == q["id"];
            bgColor: str = "";
            borderColor: str = "";
            fontWeight: str = "";
            if isSelected {
                bgColor = "#eff6ff";
                borderColor = "1px solid #93c5fd";
                fontWeight = "500";
            } else {
                bgColor = "white";
                borderColor = "1px solid #e5e7eb";
                fontWeight = "400";
            }
            answer_text: str = q["answer"];
            item = <div key={q["id"]}>
                <button
                    onClick={lambda { select_question(q["id"]); }}
                    style={{width: "100%", padding: "0.75rem", backgroundColor: bgColor, border: borderColor, borderRadius: "0.375rem", textAlign: "left", cursor: "pointer", transition: "all 0.2s", fontSize: "0.75rem", fontWeight: fontWeight, color: "#1f2937", display: "-webkit-box", WebkitLineClamp: "2", WebkitBoxOrient: "vertical", overflow: "hidden"}}
                >
                    {q["question"]}
                </button>
                {isSelected and answer_text and <div style={{backgroundColor: "#f9fafb", padding: "0.75rem", borderRadius: "0.375rem", marginTop: "0.5rem", fontSize: "0.75rem", lineHeight: "1.5", color: "#6b7280", display: "-webkit-box", WebkitLineClamp: "5", WebkitBoxOrient: "vertical", overflow: "hidden"}}>
                    {answer_text}
                </div>}
            </div>;
            items.append(item);
        }
        return items;
    }

    <div style={{minHeight: "100vh", backgroundColor: "#f9fafb"}}>
        <div style={{maxWidth: "1200px", margin: "0 auto", padding: "2rem 1rem", display: "grid", gridTemplateColumns: "1fr 350px", gap: "2rem"}}>
            <div>
                <div style={{backgroundColor: "white", borderRadius: "0.5rem", boxShadow: "0 1px 3px rgba(0,0,0,0.1)", padding: "1.5rem"}}>
                    <h2 style={{margin: "0 0 1.5rem 0", fontSize: "1.5rem", fontWeight: "600"}}>Ask a Question</h2>

                    {currentQuestionId and <div style={{marginBottom: "2rem", paddingBottom: "1.5rem", borderBottom: "1px solid #e5e7eb"}}>
                        <p style={{margin: "0 0 0.75rem 0", fontWeight: "600", color: "#1f2937"}}>{currentQuestionText}</p>
                        <div style={{backgroundColor: "#f3f4f6", padding: "1rem", borderRadius: "0.375rem", marginBottom: "1rem", minHeight: "80px", lineHeight: "1.6"}}>
                            {currentAnswer if currentAnswer else <span style={{color: "#9ca3af", fontSize: "0.875rem"}}>Waiting for response...</span>}
                        </div>
                        {streaming and <button
                            onClick={lambda { stop_streaming(); }}
                            style={{padding: "0.5rem 1rem", backgroundColor: "#ef4444", color: "white", border: "none", borderRadius: "0.375rem", cursor: "pointer", fontSize: "0.875rem", fontWeight: "500"}}
                        >
                            Stop
                        </button>}
                        {not streaming and currentAnswer and <div style={{color: "#10b981", fontSize: "0.875rem", fontWeight: "500"}}>✓ Saved</div>}
                    </div>}

                    <div style={{display: "flex", gap: "0.75rem", flexDirection: "column"}}>
                        <textarea
                            placeholder="Ask anything... (e.g., 'Explain photosynthesis', 'What is the capital of France?')"
                            value={currentQuestion}
                            onChange={lambda (e: ChangeEvent) { currentQuestion = e.target.value; }}
                            disabled={streaming}
                            style={{width: "100%", padding: "0.75rem", border: "1px solid #d1d5db", borderRadius: "0.375rem", fontSize: "0.875rem", fontFamily: "inherit", boxSizing: "border-box", minHeight: "100px", resize: "vertical"}}
                        />
                        <button
                            onClick={lambda { ask_question(); }}
                            disabled={buttonDisabled}
                            style={{padding: "0.75rem 1.5rem", backgroundColor: buttonBgColor, color: "white", border: "none", borderRadius: "0.375rem", fontWeight: "500", cursor: buttonCursor, fontSize: "0.875rem"}}
                        >
                            {buttonText}
                        </button>
                    </div>
                </div>
            </div>

            <div>
                <div style={{backgroundColor: "white", borderRadius: "0.5rem", boxShadow: "0 1px 3px rgba(0,0,0,0.1)", padding: "1.5rem"}}>
                    <h3 style={{margin: "0 0 1rem 0", fontSize: "1.125rem", fontWeight: "600"}}>History</h3>
                    {len(questions) == 0 and <p style={{color: "#9ca3af", fontSize: "0.875rem", margin: "0"}}>No questions yet. Ask one to get started!</p>}
                    {len(questions) > 0 and <div style={{display: "flex", flexDirection: "column", gap: "0.75rem"}}>
                        {render_question_items()}
                    </div>}
                </div>
            </div>
        </div>
    </div>
}
