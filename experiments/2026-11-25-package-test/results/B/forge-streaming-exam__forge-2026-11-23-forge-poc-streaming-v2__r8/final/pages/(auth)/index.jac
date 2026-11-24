import from store { Question, add_question, list_questions, save_answer }

def stream_text(text: str, on_update: Callable[[str], None]) {
    words = text.split(" ");
    idx: int = 0;

    def show_next {
        if idx >= len(words) {
            return;
        }
        idx = idx + 1;
        displayed = " ".join(words[0:idx]);
        on_update(displayed);
        window.setTimeout(lambda { show_next(); }, 50);
    }

    show_next();
}

def:pub HomePage -> JsxPage {
    has questions: list[Question] = [],
        question_text: str = "",
        streaming_answer: str = "",
        full_answer: str = "",
        is_streaming: bool = False,
        selected_q: Question | None = None,
        error: str = "";

    can with entry { load(); }

    async def load {
        questions = await list_questions();
        questions = [q for q in reversed(questions)];
    }

    async def ask_question(e: FormEvent) {
        e.preventDefault();
        if not question_text.strip() {
            error = "Please enter a question";
            return;
        }
        error = "";

        q: Question | None = None;
        q = await add_question(question_text);
        if q is None {
            error = "Failed to create question";
            return;
        }

        question_text = "";
        streaming_answer = "";
        full_answer = "";
        is_streaming = True;
        selected_q = q;

        url = "/function/ask";
        body = JSON.stringify({"q_id": jid(q), "question": q.text});

        fetch(url, {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": body,
            "responseType": "text"
        }).then(lambda (resp: any) {
            if resp.ok {
                resp.text().then(lambda (text: any) {
                    full_answer = text if text else "";
                    stream_text(full_answer, lambda (displayed: str) {
                        streaming_answer = displayed;
                    });
                    window.setTimeout(lambda {
                        is_streaming = False;
                        save_answer(jid(q), full_answer);
                        q.answer = full_answer;
                    }, 100 + len(full_answer.split(" ")) * 50);
                });
            } else {
                error = "Failed to get response";
                is_streaming = False;
            }
        }).catch(lambda (err: any) {
            error = "Error: request failed";
            is_streaming = False;
        });
    }

    def stop_streaming {
        is_streaming = False;
        streaming_answer = full_answer;
        if selected_q {
            save_answer(jid(selected_q), full_answer);
            selected_q.answer = full_answer;
        }
    }

    async def view_question(q: Question) {
        selected_q = q;
        streaming_answer = q.answer;
        full_answer = q.answer;
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "2rem"}}>
        <h1>Ask a Question</h1>

        <div style={{"display": "grid", "gridTemplateColumns": "1fr 1fr", "gap": "2rem"}}>
            <div>
                <form onSubmit={ask_question} style={{"marginBottom": "2rem"}}>
                    <textarea placeholder="What would you like to know?" value={question_text}
                        onChange={lambda (e: ChangeEvent) { question_text = e.target.value; }}
                        style={{"width": "100%", "minHeight": "100px", "padding": "1rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontFamily": "inherit", "fontSize": "1rem", "boxSizing": "border-box"}}/>
                    {error and <p style={{"color": "#d32f2f", "marginTop": "0.5rem"}}>{error}</p>}
                    <button type="submit" disabled={is_streaming}
                        style={{"marginTop": "1rem", "padding": "0.75rem 1.5rem", "cursor": "pointer", "backgroundColor": "#1976d2", "color": "white", "border": "none", "borderRadius": "4px", "fontWeight": "bold"}}>
                        {is_streaming and "Thinking..."}
                        {not is_streaming and "Ask"}
                    </button>
                </form>

                <h2 style={{"fontSize": "1.2rem", "marginBottom": "1rem"}}>History</h2>
                <div style={{"maxHeight": "500px", "overflowY": "auto"}}>
                    {len(questions) == 0 and <p style={{"color": "#666"}}>No questions yet</p>}
                    {[
                        <div key={jid(q)}
                            onClick={lambda { view_question(q); }}
                            style={{"padding": "1rem", "marginBottom": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "cursor": "pointer"}}
                        >
                            <p style={{"margin": "0 0 0.5rem 0", "fontWeight": "bold"}}>{q.text}</p>
                            <p style={{"margin": "0", "color": "#666", "fontSize": "0.9rem"}}>{q.created}</p>
                        </div>
                        for q in questions
                    ]}
                </div>
            </div>

            <div style={{"borderLeft": "1px solid #ddd", "paddingLeft": "2rem"}}>
                {selected_q and <div>
                    <h2>Answer</h2>
                    <div style={{"backgroundColor": "#f9f9f9", "padding": "1rem", "borderRadius": "4px", "minHeight": "200px", "lineHeight": "1.6", "overflowY": "auto", "maxHeight": "400px", "whiteSpace": "preWrap", "wordWrap": "breakWord"}}>
                        {streaming_answer or <p style={{"color": "#999"}}>Waiting for response...</p>}
                    </div>
                    {is_streaming and <button onClick={stop_streaming}
                        style={{"marginTop": "1rem", "padding": "0.75rem 1.5rem", "cursor": "pointer", "backgroundColor": "#f44336", "color": "white", "border": "none", "borderRadius": "4px", "fontWeight": "bold"}}>
                        Stop
                    </button>}
                </div> or <div>
                    <p style={{"color": "#999"}}>Select a question to view the answer</p>
                </div>}
            </div>
        </div>
    </div>
}
