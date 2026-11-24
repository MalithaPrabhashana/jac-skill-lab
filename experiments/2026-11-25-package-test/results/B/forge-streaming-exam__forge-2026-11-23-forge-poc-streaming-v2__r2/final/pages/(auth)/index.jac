import from "@jac/runtime" { Link, useNavigate }
import from main { add_question, get_questions, ask_streaming, save_answer }

def:pub HomePage -> JsxPage {
    has questions: list[any] = [];
    has question_text: str = "";
    has streaming_text: str = "";
    has is_streaming: bool = False;
    has selected_q_title: str = "";

    can with [] entry { reload_questions(); }

    async def reload_questions {
        questions = await get_questions();
    }

    async def ask {
        if not question_text.strip() {
            return;
        }
        q: Question | None = await add_question(question_text);
        if q is None {
            return;
        }
        selected_q_title = question_text;
        streaming_text = "";
        is_streaming = True;

        fetch_text: str = "";
        try {
            resp = await fetch("/function/ask_streaming", {
                "method": "POST",
                "headers": {"Content-Type": "application/json"},
                "body": JSON.stringify({"question_title": question_text})
            });

            if resp.ok {
                reader = resp.body.getReader();
                decoder = TextDecoder();
                buffer: str = "";

                while is_streaming {
                    result = await reader.read();
                    if result.done {
                        break;
                    }

                    chunk: str = decoder.decode(result.value, {"stream": True});
                    buffer = buffer + chunk;

                    lines: list[str] = buffer.split("\n");
                    for i in range(0, len(lines) - 1) {
                        line: str = lines[i];
                        if line.startswith("data: ") {
                            data_str: str = line[6:];
                            if data_str == "{}" {
                                break;
                            }
                            if len(data_str) > 0 {
                                try {
                                    word_obj = JSON.parse(data_str);
                                    word_str: str = word_obj as str;
                                    streaming_text = streaming_text + word_str;
                                    fetch_text = fetch_text + word_str;
                                } except (e) {
                                }
                            }
                        }
                    }
                    buffer = lines[-1] if lines else "";
                }
            }
        } except (e) {
        }

        is_streaming = False;
        await save_answer(question_text, fetch_text);
        await reload_questions();
        question_text = "";
    }

    button_text: str = "⏳ Thinking..." if is_streaming else "✨ Ask";
    selected_q: any = None;
    for q in questions {
        if (q as any).title == selected_q_title {
            selected_q = q;
            break;
        }
    }
    display_text: str = "";
    if selected_q_title == question_text and is_streaming {
        display_text = streaming_text;
    } elif selected_q is not None {
        display_text = (selected_q as any).answer if (selected_q as any).answer else "Loading...";
    } else {
        display_text = "";
    }

    <div style={{"display": "grid", "gridTemplateColumns": "250px 1fr", "gap": "1rem", "padding": "1rem"}}>
        <div style={{"backgroundColor": "white", "borderRadius": "8px", "padding": "1rem", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
            <h2 style={{"marginTop": 0, "fontSize": "1.1rem", "marginBottom": "1rem"}}>📋 History</h2>
            {len(questions) == 0 and <p style={{"color": "#666"}}>No questions yet</p>}
            {[
                <div key={(q as any).title}
                    onClick={lambda { selected_q_title = (q as any).title; }}
                    style={{"padding": "0.75rem", "marginBottom": "0.5rem", "backgroundColor": "#f9f9f9", "cursor": "pointer", "borderRadius": "4px", "border": "1px solid #ddd"}}>
                    <p style={{"margin": "0 0 0.3rem 0", "fontWeight": "bold", "fontSize": "0.9rem", "overflow": "hidden", "textOverflow": "ellipsis", "whiteSpace": "nowrap"}}>{(q as any).title}</p>
                    <p style={{"margin": 0, "fontSize": "0.75rem", "color": "#999"}}>Details</p>
                </div>
                for q in questions
            ]}
        </div>

        <div style={{"display": "flex", "flexDirection": "column", "gap": "1rem"}}>
            <div style={{"backgroundColor": "white", "borderRadius": "8px", "padding": "1.5rem", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)"}}>
                <h2 style={{"marginTop": 0, "marginBottom": "1rem"}}>Ask a Question</h2>
                <textarea
                    placeholder="Type your question here..."
                    value={question_text}
                    onChange={lambda (e: ChangeEvent) { question_text = e.target.value; }}
                    disabled={is_streaming}
                    style={{"width": "100%", "minHeight": "80px", "padding": "0.75rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "sans-serif", "fontSize": "1rem", "boxSizing": "border-box"}}/>
                <div style={{"marginTop": "1rem", "display": "flex", "gap": "0.5rem"}}>
                    <button
                        onClick={lambda { ask(); }}
                        disabled={is_streaming or not question_text.strip()}
                        style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                        {button_text}
                    </button>
                    {is_streaming and <button
                        onClick={lambda { is_streaming = False; }}
                        style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#e74c3c", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontWeight": "bold"}}>
                        ⏹ Stop
                    </button>}
                </div>
            </div>

            <div style={{"backgroundColor": "white", "borderRadius": "8px", "padding": "1.5rem", "boxShadow": "0 2px 4px rgba(0,0,0,0.1)", "flex": 1, "display": "flex", "flexDirection": "column"}}>
                {selected_q_title and selected_q is not None and
                    <div>
                        <h3 style={{"marginTop": 0, "marginBottom": "1rem"}}>
                            {selected_q_title}
                        </h3>
                        <div style={{"backgroundColor": "#f9f9f9", "padding": "1rem", "borderRadius": "4px", "flex": 1, "overflowY": "auto", "lineHeight": "1.6"}}>
                            {display_text}
                        </div>
                    </div>
                }
                {not selected_q_title and
                    <p style={{"color": "#999", "textAlign": "center", "margin": "auto"}}>Select a question to view the answer</p>
                }
            </div>
        </div>
    </div>
}
