import from store {
    Question, create_question, get_user_questions, get_question,
    answer_question, save_answer
}

def:pub app -> JsxElement {
    has user_id: str = "user_123",
        questions: list[Question] = [],
        question_text: str = "",
        streaming: bool = False,
        pending_answer: str = "",
        active_id: str = "";

    can with entry { load(); }

    async def load {
        questions = await get_user_questions(user_id);
    }

    async def ask(e: FormEvent) {
        e.preventDefault();
        if question_text.strip() == "" { return; }

        made = await create_question(user_id, question_text);
        if made is None { return; }

        question_text = "";
        active_id = jid(made);
        pending_answer = "";
        streaming = True;
        await load();

        stream_response(user_id, active_id);
    }

    async def stream_response(uid: str, qid: str) {
        sc = AbortController();
        resp = await fetch(
            "/function/answer_question",
            {
                "method": "POST",
                "headers": {"Content-Type": "application/json"},
                "body": JSON.stringify({"user_id": uid, "question_id": qid}),
                "signal": sc.signal
            }
        );

        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer = "";
        full_answer = "";
        done = False;

        while not done {
            result = await reader.read();
            done = result.done;
            if done { break; }

            chunk = decoder.decode(result.value, {"stream": True});
            buffer = buffer + chunk;

            lines = buffer.split("\n");
            for i in range(len(lines) - 1) {
                line = lines[i];
                if line.startswith("data: ") {
                    json_text = line[6:];
                    if json_text != "" and json_text != "{}" {
                        word: str = str(JSON.parse(json_text));
                        pending_answer = pending_answer + word;
                        full_answer = full_answer + word;
                    }
                }
            }
            buffer = lines[-1];
        }

        streaming = False;
        if full_answer.strip() != "" {
            await save_answer(uid, qid, full_answer);
            await load();
        }
    }

    def stop_streaming {
        streaming = False;
        active_id = "";
    }

    return <div style={{"fontFamily": "system-ui", "maxWidth": "800px", "margin": "0 auto", "padding": "20px"}}>
        <h1>Study Helper</h1>

        <div style={{"marginBottom": "30px", "padding": "20px", "border": "1px solid #ccc", "borderRadius": "8px"}}>
            <form onSubmit={ask}>
                <textarea
                    placeholder="Ask a question..."
                    value={question_text}
                    onChange={lambda (e: ChangeEvent) { question_text = e.target.value; }}
                    style={{"width": "100%", "minHeight": "80px", "padding": "10px", "fontFamily": "inherit", "fontSize": "16px", "borderRadius": "4px", "border": "1px solid #ddd"}}
                    disabled={streaming}
                />
                <div style={{"marginTop": "10px", "display": "flex", "gap": "10px"}}>
                    <button type="submit" disabled={streaming or question_text.strip() == ""}>Ask</button>
                    {streaming if <button type="button" onClick={stop_streaming}>Stop</button> else <div/>}
                </div>
            </form>
        </div>

        <div>
            <h2>Your Questions</h2>
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={jid(q)} style={{"padding": "15px", "marginBottom": "10px", "backgroundColor": "#fff", "border": "1px solid #ddd", "borderRadius": "4px", "cursor": "pointer"}} onClick={lambda { active_id = jid(q); }}>
                        <div style={{"fontWeight": "bold"}}>
                            {q.question_text}
                        </div>
                        <div style={{"fontSize": "12px", "color": "#666", "marginTop": "5px"}}>
                            {q.answer_text if q.answer_text else "No answer yet"}
                        </div>
                    </li>
                    for q in questions
                ]}
            </ul>
        </div>

        {active_id if (
            <div style={{"marginTop": "30px", "padding": "20px", "backgroundColor": "#f0f0f0", "borderRadius": "8px"}}>
                {[
                    <div key={jid(q)}>
                        <h3>{q.question_text}</h3>
                        <div style={{"whiteSpace": "pre-wrap", "marginTop": "10px"}}>
                            {pending_answer if pending_answer else q.answer_text}
                        </div>
                        {streaming if <div style={{"marginTop": "10px", "fontStyle": "italic"}}>Streaming...</div> else <div/>}
                        <button onClick={lambda { active_id = ""; }} style={{"marginTop": "10px"}}>Back to List</button>
                    </div>
                    for q in questions if jid(q) == active_id
                ]}
            </div>
        ) else <div/>}
    </div>;
}