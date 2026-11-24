import from store { add_question, list_questions, get_question, save_answer, Question, ask }


def:pub app -> JsxElement {
    has user_id: str = "",
        questions: list[Question] = [],
        selected_id: str | None = None,
        input_text: str = "",
        streaming: bool = False,
        streaming_text: str = "",
        is_loading: bool = False;

    can with entry { init_user(); }

    async def init_user {
        w: any = window;
        storage: any = w.localStorage;
        u_id: any = storage.getItem("study_user_id");
        if u_id is not None {
            user_id = str(u_id);
        } else {
            user_id = "user_" + str(Math.random() * 1000000);
            storage.setItem("study_user_id", user_id);
        }
        await load_history();
    }

    async def load_history {
        questions = await list_questions(user_id);
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() { return; }

        q_text = input_text.strip();
        input_text = "";
        is_loading = True;

        q = await add_question(user_id, q_text);
        if q is None {
            is_loading = False;
            return;
        }

        await load_history();
        selected_id = jid(q);
        is_loading = False;
        await start_streaming(jid(q), q_text);
    }

    async def start_streaming(q_id: str, q_text: str) {
        streaming = True;
        streaming_text = "";

        fetch_url = "/function/ask";
        fetch_opts = {
            "method": "POST",
            "headers": { "Content-Type": "application/json" },
            "body": JSON.stringify({ "user_id": user_id, "question_id": q_id, "question_text": q_text })
        };

        resp = await fetch(fetch_url, fetch_opts);
        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer = "";

        loop = True;
        while loop {
            res = await reader.read();
            if res.done {
                loop = False;
            } else {
                chunk = decoder.decode(res.value, { "stream": True });
                buffer += chunk;
                lines = buffer.split("\n");
                buffer = lines[-1];

                for i in range(len(lines) - 1) {
                    line = lines[i];
                    if line.startswith("data: ") {
                        data_str = line[6:];
                        if data_str and data_str != "{}" {
                            stripped_data: str = data_str;
                            if stripped_data.startswith("\"") and stripped_data.endswith("\"") {
                                stripped_data = stripped_data[1:-1];
                            }
                            streaming_text += stripped_data;
                        }
                    }
                }
            }
        }

        await save_answer(user_id, q_id, streaming_text);
        await load_history();
        streaming = False;
    }

    async def select_question(q_id: str) {
        selected_id = q_id;
        streaming_text = "";
    }

    selected_q = None;
    if selected_id is not None {
        for q in questions {
            if jid(q) == selected_id {
                selected_q = q;
                break;
            }
        }
    }

    <div style={{ "display": "flex", "height": "100vh", "fontFamily": "system-ui", "backgroundColor": "#fafafa" }}>
        <div style={{ "flex": "0 0 300px", "borderRight": "1px solid #ddd", "overflow": "auto", "padding": "16px", "backgroundColor": "white" }}>
            <h2 style={{ "margin": "0 0 16px 0", "fontSize": "18px" }}>History</h2>
            <ul style={{ "listStyle": "none", "padding": "0", "margin": "0" }}>
                {[
                    <li key={jid(q)} style={{ "marginBottom": "8px", "padding": "8px", "borderRadius": "4px", "backgroundColor": "#e8f0fe" if (selected_id == jid(q)) else "transparent", "cursor": "pointer" }} onClick={lambda { select_question(jid(q)); }}>
                        {q.text}
                    </li>
                    for q in questions
                ]}
            </ul>
        </div>

        <div style={{ "flex": "1", "display": "flex", "flexDirection": "column", "padding": "16px" }}>
            <div style={{ "marginBottom": "16px", "display": "flex", "gap": "8px" }}>
                <form onSubmit={handle_submit} style={{ "flex": "1", "display": "flex", "gap": "8px" }}>
                    <input
                        type="text"
                        placeholder="Ask a question..."
                        value={input_text}
                        onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                        style={{ "flex": "1", "padding": "8px", "borderRadius": "4px", "border": "1px solid #ddd" }}
                        disabled={streaming or is_loading}
                    />
                    <button
                        type="submit"
                        style={{ "padding": "8px 16px", "borderRadius": "4px", "border": "1px solid #ddd", "backgroundColor": "#f0f0f0", "cursor": "pointer", "fontWeight": "500" }}
                        disabled={streaming or is_loading}
                    >
                        {"Loading..." if is_loading else "Ask"}
                    </button>
                </form>
                {streaming and
                    <button
                        type="button"
                        onClick={lambda { streaming = False; }}
                        style={{ "padding": "8px 16px", "borderRadius": "4px", "border": "1px solid #ff6b6b", "backgroundColor": "#ffe0e0", "color": "#c92a2a", "cursor": "pointer", "fontWeight": "500" }}
                    >
                        Stop
                    </button>
                }
            </div>

            <div style={{ "flex": "1", "overflow": "auto", "padding": "16px", "backgroundColor": "white", "borderRadius": "4px", "border": "1px solid #ddd" }}>
                {selected_q and
                    <div>
                        <h3 style={{ "margin": "0 0 16px 0", "fontSize": "16px", "color": "#333" }}>{selected_q.text}</h3>
                        <div style={{ "lineHeight": "1.6", "whiteSpace": "pre-wrap", "wordWrap": "break-word", "color": "#555" }}>
                            {streaming_text if streaming else selected_q.answer}
                        </div>
                    </div>
                }
                {not selected_q and
                    <div style={{ "color": "#999", "textAlign": "center", "paddingTop": "40px" }}>
                        Select a question or ask a new one
                    </div>
                }
            </div>
        </div>
    </div>
}
