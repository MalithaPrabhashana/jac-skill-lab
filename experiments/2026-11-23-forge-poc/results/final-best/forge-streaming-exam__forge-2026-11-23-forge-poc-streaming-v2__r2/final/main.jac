import time;
import from store { Question, add_question, list_questions, ask, save_answer }

def:pub app -> JsxElement {
    has questions: list[dict[str, str]] = [],
        currentQuestion: dict[str, str] | None = None,
        input: str = "",
        streaming: bool = False,
        pending: str = "",
        userId: str = "";

    can with entry { init_user(); load(); }

    async def init_user {
        userId = "user_" + str(int(time.time() * 1000000));
    }

    async def load {
        result = await list_questions(userId);
        questions = result["questions"];
        if len(questions) > 0 and currentQuestion is None {
            currentQuestion = questions[-1];
        }
    }

    async def askQuestion(e: FormEvent) {
        e.preventDefault();
        if not input.strip() { return; }

        result = await add_question(userId, input);
        if not result { return; }

        input = "";
        currentQuestion = result;
        await load();
        streaming = True;
        pending = "";

        await stream_answer(result["id"], result["text"]);

        streaming = False;
        await load();
    }

    async def stream_answer(q_id: str, question: str) {
        resp = await fetch("/function/ask", {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify({"q_id": q_id, "question": question})
        });

        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer = "";
        done_reading = False;

        while not done_reading {
            result = await reader.read();
            if result.done { done_reading = True; break; }

            chunk = decoder.decode(result.value, {"stream": True});
            buffer += chunk;

            lines = buffer.split("\n");
            buffer = lines[-1];

            for line in lines[:-1] {
                stripped = line.strip();
                if not stripped { continue; }
                if "event: end" in stripped { done_reading = True; break; }
                if "data: " in stripped {
                    txt = stripped[6:];
                    parsed = JSON.parse(txt);
                    pending += str(parsed);
                }
            }
        }

        await save_answer(q_id, pending);
    }

    async def stop_streaming {
        streaming = False;
    }

    async def select_question(q: dict[str, str]) {
        currentQuestion = q;
        pending = "";
    }

    <div style={{ display: "flex", height: "100vh" }}>
        <div style={{ width: "250px", borderRight: "1px solid #ddd", padding: "15px", overflowY: "auto", backgroundColor: "#f9f9f9" }}>
            <h3>Questions</h3>
            <div>
                {[
                    <div key={q["id"]} style={{ padding: "10px", marginBottom: "10px", backgroundColor: "#fff", border: "1px solid #ddd", borderRadius: "4px", cursor: "pointer", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }} onClick={lambda { select_question(q); }}>
                        {q["text"]}
                    </div>
                    for q in questions
                ]}
            </div>
        </div>

        <div style={{ flex: 1, padding: "20px", display: "flex", flexDirection: "column" }}>
            <form onSubmit={askQuestion} style={{ marginBottom: "20px" }}>
                <div style={{ display: "flex", gap: "10px" }}>
                    <input
                        type="text"
                        placeholder="Ask a question..."
                        value={input}
                        onChange={lambda (e: ChangeEvent) { input = e.target.value; }}
                        disabled={streaming}
                        style={{ flex: 1, padding: "10px", fontSize: "16px" }}
                    />
                    <button type="submit" disabled={streaming} style={{ padding: "10px 20px" }}>
                        {streaming and "Asking..." or "Ask"}
                    </button>
                    {streaming and <button type="button" onClick={lambda { stop_streaming(); }} style={{ padding: "10px 20px", backgroundColor: "#ff9800", color: "white" }}>
                        Stop
                    </button> or None}
                </div>
            </form>

            {currentQuestion and <div style={{ flex: 1, border: "1px solid #ddd", padding: "15px", borderRadius: "4px", overflowY: "auto", backgroundColor: "#fafafa" }}>
                <h3>Q: {currentQuestion["text"]}</h3>
                <div style={{ marginTop: "15px", lineHeight: "1.6" }}>
                    {streaming and pending or currentQuestion["answer"]}
                    {streaming and <span style={{ marginLeft: "4px", animation: "blink 1s infinite" }}>▌</span> or None}
                </div>
            </div> or None}

            {not currentQuestion and <div style={{ flex: 1, display: "flex", alignItems: "center", justifyContent: "center", color: "#999" }}>
                <p>Ask a question to get started</p>
            </div> or None}

            <style>{"""
                @keyframes blink {{
                    0%, 50% {{ opacity: 1; }}
                    51%, 100% {{ opacity: 0; }}
                }}
            """}</style>
        </div>
    </div>
}
