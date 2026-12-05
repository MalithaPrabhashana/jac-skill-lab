import from "@jac/runtime" { ChangeEvent, useNavigate, jacIsLoggedIn }
import from store { Question, add_question, ask_question, get_questions }

def:pub HomePage -> JsxPage {
    has questions: list[Question] = [];
    has question_text: str = "";
    has current_answer: str = "";
    has is_loading: bool = False;
    has display_text: str = "";
    has is_streaming: bool = False;
    has should_stop: bool = False;
    has loggedIn: bool = jacIsLoggedIn();

    nav = useNavigate();

    can with [questions] entry {
        load_questions();
    }

    can with [loggedIn] entry {
        if not loggedIn {
            nav("/login");
        }
    }

    async def load_questions {
        questions = await get_questions();
    }

    async def ask {
        if not question_text.strip() {
            return;
        }
        is_loading = True;
        is_streaming = True;
        should_stop = False;
        display_text = "";
        current_answer = "";

        await add_question(question_text);
        answer_text: str = await ask_question(question_text);
        current_answer = answer_text;
        display_text = answer_text;

        question_text = "";
        is_loading = False;
        is_streaming = False;

        await load_questions();
    }

    def stop_streaming {
        should_stop = True;
        display_text = current_answer;
        is_streaming = False;
    }

    <div>
        <div style={{display: "flex", gap: "2rem"}}>
            <div style={{flex: 1}}>
                <h1>Ask a Question</h1>
                <textarea
                    placeholder="What would you like to know?"
                    value={question_text}
                    onChange={lambda (e: ChangeEvent) { question_text = e.target.value; }}
                    disabled={is_loading}
                    style={{
                        width: "100%",
                        minHeight: "100px",
                        padding: "0.75rem",
                        border: "1px solid #ddd",
                        borderRadius: "4px",
                        fontSize: "1rem",
                        boxSizing: "border-box"
                    }}
                />
                <div style={{marginTop: "1rem"}}>
                    <button
                        onClick={lambda { ask(); }}
                        disabled={is_loading}
                        style={{
                            padding: "0.75rem 1.5rem",
                            backgroundColor: "#4CAF50",
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: "pointer",
                            fontSize: "1rem",
                            marginRight: "0.5rem"
                        }}
                    >
                        Ask
                    </button>
                    {is_streaming and <button
                        onClick={lambda { stop_streaming(); }}
                        style={{
                            padding: "0.75rem 1.5rem",
                            backgroundColor: "#FF6B6B",
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: "pointer",
                            fontSize: "1rem"
                        }}
                    >
                        Stop
                    </button>}
                </div>

                {len(display_text) > 0 and <div style={{
                    borderRadius: "4px",
                    padding: "1.5rem",
                    backgroundColor: "#f5f5f5",
                    border: "1px solid #ddd",
                    lineHeight: "1.6",
                    marginTop: "2rem",
                    whiteSpace: "pre-wrap"
                }}>
                    {display_text}
                </div>}
            </div>

            <div style={{
                width: "250px",
                borderLeft: "1px solid #ddd",
                paddingLeft: "1.5rem"
            }}>
                <h2>History</h2>
                {len(questions) == 0 and <p>No questions yet</p>}
                {for q in questions {
                    <button
                        onClick={lambda { question_text = q.title; }}
                        style={{
                            width: "100%",
                            padding: "0.75rem",
                            marginBottom: "0.5rem",
                            backgroundColor: "white",
                            border: "1px solid #ddd",
                            borderRadius: "4px",
                            cursor: "pointer",
                            textAlign: "left",
                            fontSize: "0.9rem",
                            overflow: "hidden",
                            textOverflow: "ellipsis",
                            whiteSpace: "nowrap"
                        }}
                    >
                        {q.title}
                    </button>
                }}
            </div>
        </div>
    </div>
}
