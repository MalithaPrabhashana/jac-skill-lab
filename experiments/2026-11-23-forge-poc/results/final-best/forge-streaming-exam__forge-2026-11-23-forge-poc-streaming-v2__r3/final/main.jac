import time;
import from jaclang.byllm.lib { Model }
import from typing { Generator }

glob reply_llm = Model(model_name="gpt-4o-mini");

node User {
    has session_id: str;
}

node Question {
    has session_id: str,
        question: str,
        answer: str = "",
        created_at: str = "";
}

def:pub get_or_create_user(session_id: str) -> User | None {
    for u in [root -->][?:User] {
        if u.session_id == session_id { return u; }
    }
    return root ++> User(session_id=session_id);
}

def:pub list_questions(session_id: str) -> list[Question] {
    result: list[Question] = [];
    for q in [root -->][?:Question] {
        if q.session_id == session_id { result.append(q); }
    }
    return result;
}

def:pub add_question(session_id: str, question: str) -> Question | None {
    if not question.strip() { return None; }
    import datetime;
    now = str(datetime.datetime.now());
    return root ++> Question(
        session_id=session_id,
        question=question.strip(),
        created_at=now
    );
}

def:pub get_question(session_id: str, q_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if q.session_id == session_id and jid(q) == q_id { return q; }
    }
    return None;
}

def:pub update_answer(session_id: str, q_id: str, answer: str) -> bool {
    for q in [root -->][?:Question] {
        if q.session_id == session_id and jid(q) == q_id {
            q.answer = answer;
            return True;
        }
    }
    return False;
}

def:priv generate_answer(question: str) -> str by reply_llm();
sem generate_answer = "Answer the user's question clearly and concisely.";
sem generate_answer.question = "The user's question.";

def:pub ask(session_id: str, q_id: str, question: str) -> None {
    q = get_question(session_id, q_id);
    if q is None { return; }

    def stream -> Generator[str, None, None] {
        full = generate_answer(question);
        for w in full.split(" ") {
            time.sleep(0.03);
            yield w + " ";
        }
    }
    report stream();
}

def:pub app -> JsxElement {
    has session_id: str = "",
        questions: list[Question] = [],
        current_q_id: str = "",
        current_question: Question | None = None,
        input_text: str = "",
        is_streaming: bool = False,
        streaming_answer: str = "";

    can with entry {
        session_id = "";
        load_questions();
    }

    async def load_questions {
        if session_id == "" {
            session_id = str(Math.random() * 1e17) + "_" + str(Date.now());
        }
        get_or_create_user(session_id);
        questions = await list_questions(session_id);
    }

    async def new_question(e: FormEvent) {
        e.preventDefault();
        if not input_text.strip() { return; }

        q: Question | None = await add_question(session_id, input_text);
        if q is None { return; }

        current_q_id = jid(q);
        current_question = q;
        is_streaming = True;
        streaming_answer = "";
        input_text = "";

        await load_questions();
        await stream_answer();
    }

    async def stream_answer {
        if current_q_id == "" { return; }
        if current_question is None { return; }

        resp = await fetch("/function/ask", {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify({
                "session_id": session_id,
                "q_id": current_q_id,
                "question": current_question.question
            })
        });

        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer = "";

        while True {
            result = await reader.read();
            if result.done { break; }

            chunk = decoder.decode(result.value, {"stream": True});
            buffer += chunk;
            lines = buffer.split("\n");

            for i in range(len(lines) - 1) {
                line = lines[i];
                if line.startswith("data: ") {
                    word = line[6:];
                    if word.startswith("\"") and word.endswith("\"") {
                        word = word[1:-1];
                    }
                    streaming_answer += word;
                }
            }
            buffer = lines[-1];
        }

        is_streaming = False;
        if current_q_id != "" {
            await update_answer(session_id, current_q_id, streaming_answer);
            await load_questions();
        }
    }

    async def stop_stream {
        is_streaming = False;
        if current_q_id != "" {
            await update_answer(session_id, current_q_id, streaming_answer);
            await load_questions();
        }
    }

    async def select_question(q_id: str) {
        for q in questions {
            if jid(q) == q_id {
                current_q_id = q_id;
                current_question = q;
                is_streaming = False;
                streaming_answer = q.answer;
                break;
            }
        }
    }

    <div style={{"display": "flex", "height": "100vh", "fontFamily": "system-ui, sans-serif"}}>
        <div style={{"width": "280px", "borderRight": "1px solid #e0e0e0", "overflowY": "auto", "padding": "16px"}}>
            <h2>Questions</h2>
            {len(questions) == 0 and <p style={{"color": "#666", "fontSize": "14px"}}>No questions yet</p>}
            {[
                <div
                    key={jid(q)}
                    onClick={lambda { select_question(jid(q)); }}
                    style={{
                        "padding": "12px",
                        "marginBottom": "8px",
                        "backgroundColor": "#f5f5f5",
                        "borderRadius": "6px",
                        "cursor": "pointer",
                        "fontSize": "13px",
                        "wordBreak": "break-word",
                        "lineHeight": "1.4"
                    }}
                >
                    {q.question}
                </div>
                for q in questions
            ]}
        </div>

        <div style={{"flex": "1", "display": "flex", "flexDirection": "column", "padding": "32px"}}>
            <form onSubmit={new_question} style={{"marginBottom": "24px"}}>
                <div style={{"display": "flex", "gap": "8px"}}>
                    <input
                        type="text"
                        placeholder="Ask a question..."
                        value={input_text}
                        onChange={lambda (e: ChangeEvent) { input_text = e.target.value; }}
                        disabled={is_streaming}
                        style={{
                            "flex": "1",
                            "padding": "12px",
                            "fontSize": "16px",
                            "border": "1px solid #ccc",
                            "borderRadius": "6px"
                        }}
                    />
                    <button
                        type="submit"
                        disabled={is_streaming or not input_text.strip()}
                        style={{
                            "padding": "12px 24px",
                            "backgroundColor": "#2196F3",
                            "color": "white",
                            "border": "none",
                            "borderRadius": "6px",
                            "cursor": "pointer",
                            "fontSize": "16px"
                        }}
                    >
                        Ask
                    </button>
                </div>
            </form>

            <div style={{"flex": "1", "overflowY": "auto"}}>
                {current_question is None and <p style={{"color": "#999"}}>Select a question or ask a new one</p>}
                {current_question is not None and
                    <div>
                        <h3 style={{"marginTop": "0", "color": "#333"}}>{current_question.question}</h3>
                        <div style={{
                            "backgroundColor": "#fafafa",
                            "padding": "16px",
                            "borderRadius": "6px",
                            "lineHeight": "1.6",
                            "minHeight": "100px"
                        }}>
                            {streaming_answer}
                            {is_streaming and <span style={{"animation": "blink 1s infinite"}}>▌</span>}
                        </div>
                        {is_streaming and
                            <button
                                onClick={stop_stream}
                                style={{
                                    "marginTop": "16px",
                                    "padding": "10px 20px",
                                    "backgroundColor": "#ff9800",
                                    "color": "white",
                                    "border": "none",
                                    "borderRadius": "6px",
                                    "cursor": "pointer"
                                }}
                            >
                                Stop
                            </button>
                        }
                    </div>
                }
            </div>
        </div>
    </div>
}
