import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn, SignupResult }
import from store { Question, create_question, stream_answer, save_answer, list_questions, delete_question }

def:pub Login(onDone: Callable[[], None]) -> JsxElement {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        onDone();
    }

    async def signUp {
        res: SignupResult | None = None;
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div>
        <h1>Study Helper</h1>
        <p>Ask questions and get instant AI answers with streaming response.</p>
        <input
            placeholder="Username"
            value={username}
            onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
        />
        <input
            placeholder="Password"
            type="password"
            value={password}
            onChange={lambda (e: ChangeEvent) { password = e.target.value; }}
        />
        <div>
            <button onClick={lambda { signUp(); }}>Sign up</button>
            <button onClick={lambda { logIn(); }}>Log in</button>
        </div>
        {error and <p>{error}</p>}
    </div>
}

def:pub StudyHelper -> JsxElement {
    has questions: list[Question] = [];
    has streaming: bool = False;
    has current_answer: str = "";
    has current_question: str = "";
    has selected_question: Question | None = None;
    has current_question_id: str = "";

    can with entry { load(); }

    async def load {
        questions = await list_questions();
    }

    async def handleAsk(e: FormEvent) {
        e.preventDefault();
        if not current_question.strip() {
            return;
        }

        qid: str = "";
        qid = await create_question(current_question);
        if not qid {
            return;
        }

        current_question_id = qid;
        streaming = True;
        current_answer = "";
        selected_question = None;

        await streamAnswer(qid);
    }

    async def streamAnswer(qid: str) {
        response = await fetch("/function/stream_answer", {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify({"question_id": qid})
        });

        reader = await response.body.getReader();
        decoder = TextDecoder();
        pending = "";
        done: bool = False;

        while not done and streaming {
            result = await reader.read();
            if result.done {
                break;
            }

            chunk = decoder.decode(result.value, {"stream": True});
            pending += chunk;

            lines = pending.split("\n");
            pending = lines[-1];

            for i in range(len(lines) - 1) {
                line = lines[i];
                if line.startswith("event: end") {
                    done = True;
                }
                if line.startswith("data: ") {
                    data_str = line[6:];
                    parsed = JSON.parse(data_str);
                    current_answer += str(parsed);
                }
            }
        }

        if current_answer {
            ok: bool = False;
            ok = await save_answer(qid, current_answer);
        }

        await load();
        current_question = "";
        streaming = False;
    }

    async def stopStreaming {
        streaming = False;
        if current_answer and current_question_id {
            ok: bool = False;
            ok = await save_answer(current_question_id, current_answer);
            await load();
        }
    }

    async def handleDelete(q: Question) {
        ok: bool = False;
        ok = await delete_question(jid(q));
        selected_question = None;
        await load();
    }

    <div>
        <div>
            <h1>Study Helper</h1>
            <button onClick={lambda { jacLogout(); }}>Log out</button>
        </div>

        <form onSubmit={handleAsk}>
            <textarea
                placeholder="Ask me anything..."
                value={current_question}
                onChange={lambda (e: ChangeEvent) { current_question = e.target.value; }}
                disabled={streaming}
            />
            <div>
                <button
                    type="submit"
                    disabled={streaming}
                >
                    Ask
                </button>
                {streaming and <button
                    onClick={lambda { stopStreaming(); }}
                    type="button"
                >
                    Stop
                </button>}
            </div>
        </form>

        {current_answer and <div>
            <p>{current_answer}</p>
            {streaming and <p>Streaming...</p>}
        </div>}

        <div>
            <div>
                <h2>Previous Questions</h2>
                {questions and len(questions) > 0 and <ul>
                    {[
                        <li key={jid(q)}>
                            <button onClick={lambda { selected_question = q; }}>
                                {q.text}
                            </button>
                        </li>
                        for q in questions
                    ]}
                </ul>}
                {not questions or len(questions) == 0 and <p>No questions yet. Ask one to get started!</p>}
            </div>

            {selected_question is not None and <div>
                <h3>{selected_question.text if selected_question else ""}</h3>
                <div>
                    {selected_question.answer if selected_question else ""}
                </div>
                <div>
                    <button onClick={lambda { selected_question = None; }}>Close</button>
                    <button onClick={lambda {
                        q: Question | None = None;
                        q = selected_question;
                        if q is not None {
                            handleDelete(q);
                        }
                    }}>Delete</button>
                </div>
            </div>}
        </div>
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();

    <div>
        {loggedIn and <StudyHelper/>}
        {not loggedIn and <Login onDone={lambda { loggedIn = True; }}/>}
    </div>
}
