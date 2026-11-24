import from "@jac/runtime" { Link }
import from store { Question, list_questions }

def:pub HomePage -> JsxPage {
    has questions: list[Question] = [],
        question: str = "",
        streaming: bool = False,
        answer: str = "",
        error: str = "";

    can with entry { load(); }

    async def load {
        questions = await list_questions();
    }

    async def ask_question {
        if not question.strip() {
            error = "Please enter a question";
            return;
        }

        error = "";
        answer = "";
        streaming = True;

        resp = await fetch("/function/stream_answer", {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify({"question": question})
        });

        if not resp.ok {
            error = "Error asking question";
            streaming = False;
            return;
        }

        reader = resp.body.getReader();
        decoder = TextDecoder();
        buffer = "";

        has_read = False;
        while not has_read {
            result = await reader.read();

            if result.done {
                streaming = False;
                question = "";
                await load();
                has_read = True;
            } else {
                chunk = decoder.decode(result.value);
                buffer += chunk;

                lines = buffer.split("\n");
                for i in range(len(lines) - 1) {
                    line = lines[i].strip();
                    if line.startswith("data: ") {
                        json_str = line[6:];
                        data = JSON.parse(json_str);
                        if isinstance(data, str) {
                            answer += data;
                        }
                    }
                }
                buffer = lines[-1];
            }
        }
    }

    async def stop_streaming {
        streaming = False;
        await load();
    }

    <div style={{"display": "flex", "gap": "20px", "minHeight": "100vh", "padding": "20px"}}>
        <div style={{"flex": "1", "display": "flex", "flexDirection": "column"}}>
            <h2>Ask a Question</h2>
            <form onSubmit={lambda (e: FormEvent) { e.preventDefault(); ask_question(); }} style={{"display": "flex", "flexDirection": "column", "gap": "10px", "marginBottom": "20px"}}>
                <textarea placeholder="Ask anything..." value={question}
                    onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                    disabled={streaming}
                    rows={4}
                    style={{"padding": "10px", "fontFamily": "monospace", "resize": "vertical", "borderRadius": "4px", "border": "1px solid #ccc"}}/>
                <div style={{"display": "flex", "gap": "10px"}}>
                    <button type="submit" disabled={streaming or not question.strip()} style={{"flex": "1", "padding": "10px", "cursor": "pointer", "borderRadius": "4px", "border": "1px solid #ccc", "backgroundColor": "#f0f0f0"}}>Ask</button>
                    {streaming and <button type="button" onClick={lambda { stop_streaming(); }} style={{"padding": "10px", "cursor": "pointer", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "4px"}}>Stop</button>}
                </div>
            </form>

            {error and <p style={{"color": "red"}}>{error}</p>}

            {(answer or streaming) and <div style={{"flex": "1", "overflowY": "auto", "padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "5px", "lineHeight": "1.6", "whiteSpace": "preWrap"}}>
                <p>{answer}</p>
                {streaming and <span style={{"animation": "blink 1s infinite"}}>▌</span>}
            </div>}
        </div>

        <div style={{"width": "300px", "borderLeft": "1px solid #ddd", "paddingLeft": "20px", "overflowY": "auto"}}>
            <h3>Recent Questions</h3>
            {len(questions) == 0 and <p style={{"color": "#666"}}>No questions yet</p>}
            <ul style={{"listStyle": "none", "padding": "0", "margin": "0"}}>
                {[
                    <li key={jid(q)} style={{"marginBottom": "15px", "paddingBottom": "10px", "borderBottom": "1px solid #eee"}}>
                        <Link to={f"/view/{jid(q)}"} style={{"textDecoration": "none", "color": "#0066cc", "fontSize": "0.9em", "fontWeight": "500", "display": "block", "marginBottom": "5px"}}>
                            {q.question[0:50]}{len(q.question) > 50 and "..." or ""}
                        </Link>
                        <div style={{"fontSize": "0.8em", "color": "#999"}}>
                            ID: {jid(q)[0:8]}...
                        </div>
                    </li>
                    for q in questions
                ]}
            </ul>
        </div>

        <style>{"""
            @keyframes blink {
                0%, 50% { opacity: 1; }
                51%, 100% { opacity: 0; }
            }
        """}</style>
    </div>
}
