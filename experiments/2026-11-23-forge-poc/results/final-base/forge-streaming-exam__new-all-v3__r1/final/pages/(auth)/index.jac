import from "@jac/runtime" { useMemo }
import from store { Question, add_question, list_questions, ask_llm, update_answer }

def:pub StudyPage -> JsxPage {
    has questions: list[Question] = [],
        input_text: str = "",
        answer: str = "",
        full_response: str = "",
        is_loading: bool = False,
        is_streaming: bool = False,
        should_stop: bool = False,
        selected_q_id: str = "",
        display_index: int = 0;

    can with entry { load_questions(); }

    async def load_questions {
        questions = await list_questions();
    }

    async def handle_ask {
        if not input_text.strip() {
            return;
        }

        question_text: str = input_text;
        input_text = "";

        # Create question
        new_q: Question | None = None;
        new_q = await add_question(question_text);
        if new_q is None {
            return;
        }

        selected_q_id = jid(new_q);
        answer = "";
        full_response = "";
        is_loading = True;
        is_streaming = True;
        should_stop = False;
        display_index = 0;

        # Get LLM response
        response: str = "";
        response = await ask_llm(question_text);

        # Save the answer
        await update_answer(jid(new_q), response);
        full_response = response;
        is_loading = False;

        # Animate character by character
        answer = "";
        display_index = 0;
        while display_index < len(response) and not should_stop {
            answer = response[0:display_index+1];
            display_index = display_index + 1;
        }

        if should_stop {
            answer = response[0:display_index];
        } else {
            answer = response;
        }

        is_streaming = False;

        # Reload questions
        await load_questions();
    }

    def handle_stop {
        should_stop = True;
        is_streaming = False;
        answer = full_response[0:display_index];
    }

    def select_question(q_id: str) {
        selected_q_id = q_id;
        for q in questions {
            if jid(q) == q_id {
                input_text = q.question;
                answer = q.answer;
                full_response = q.answer;
                is_streaming = False;
            }
        }
    }

    button_bg: str = "#ccc" if is_loading else "#1976d2";
    button_cursor: str = "not-allowed" if is_loading else "pointer";
    ask_button_text: str = "🔄 Getting answer..." if is_loading else "Ask";
    height_calc: str = "calc(100vh - 70px)";

    <div style={{ display: "flex", height: height_calc, gap: 0 }}>
        <div style={{ width: "280px", borderRight: "1px solid #e0e0e0", overflowY: "auto", padding: "1rem", backgroundColor: "#fafafa" }}>
            <h3 style={{ margin: "0 0 1rem 0", color: "#333" }}>Your Questions</h3>
            {len(questions) == 0 and <p style={{ color: "#999", fontSize: "0.9rem" }}>No questions yet. Ask one to get started!</p>}
            <div style={{ display: "flex", flexDirection: "column", gap: "0.5rem" }}>
                {[
                    <button
                        key={jid(q)}
                        onClick={lambda { select_question(jid(q)); }}
                        style={{
                            padding: "0.75rem",
                            textAlign: "left",
                            backgroundColor: "#e3f2fd" if jid(q) == selected_q_id else "white",
                            border: "1px solid #ddd",
                            borderRadius: "4px",
                            cursor: "pointer",
                            fontSize: "0.85rem",
                            overflow: "hidden",
                            textOverflow: "ellipsis",
                            whiteSpace: "nowrap",
                            transition: "all 0.2s"
                        }}
                    >
                        {q.question[0:45] + ("..." if len(q.question) > 45 else "")}
                    </button>
                    for q in questions
                ]}
            </div>
        </div>

        <div style={{ flex: 1, display: "flex", flexDirection: "column", padding: "2rem" }}>
            <div style={{ marginBottom: "2rem" }}>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "500", color: "#333" }}>Ask a question:</label>
                <textarea
                    placeholder="Type your question here..."
                    value={input_text}
                    onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                    disabled={is_loading}
                    style={{
                        width: "100%",
                        height: "90px",
                        padding: "1rem",
                        fontSize: "1rem",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        boxSizing: "border-box",
                        fontFamily: "inherit",
                        resize: "vertical",
                        opacity: 0.6 if is_loading else 1
                    }}
                />
                <div style={{ marginTop: "1rem", display: "flex", gap: "1rem" }}>
                    <button
                        onClick={lambda { handle_ask(); }}
                        disabled={is_loading or input_text.strip() == ""}
                        style={{
                            padding: "0.75rem 1.5rem",
                            fontSize: "1rem",
                            fontWeight: "500",
                            backgroundColor: button_bg,
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: button_cursor,
                            transition: "background-color 0.2s"
                        }}
                    >
                        {ask_button_text}
                    </button>

                    {is_streaming and <button
                        onClick={lambda { handle_stop(); }}
                        style={{
                            padding: "0.75rem 1.5rem",
                            fontSize: "1rem",
                            fontWeight: "500",
                            backgroundColor: "#d32f2f",
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: "pointer",
                            transition: "background-color 0.2s"
                        }}
                    >
                        ⏹ Stop
                    </button>}
                </div>
            </div>

            <div style={{ flex: 1, display: "flex", flexDirection: "column" }}>
                {answer == "" and not is_loading and <p style={{ color: "#999", fontSize: "1rem" }}>Answers will appear here...</p>}
                {(answer != "" or is_loading) and <div style={{
                    flex: 1,
                    overflow: "auto",
                    padding: "1.5rem",
                    backgroundColor: "#f9f9f9",
                    border: "1px solid #e0e0e0",
                    borderRadius: "4px",
                    whiteSpace: "pre-wrap",
                    wordWrap: "break-word",
                    lineHeight: "1.6",
                    fontSize: "1rem",
                    color: "#333"
                }}>
                    {answer}
                    {is_streaming and <span style={{ marginLeft: "0.2rem" }}>▌</span>}
                </div>}
            </div>
        </div>
    </div>
}
