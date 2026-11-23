import from "@jac/runtime" { Link, useParams }
import from store { QuestionView, get_question, save_answer }

def:pub QuestionPage -> JsxPage {
    has question: QuestionView | None = None,
        answer: str = "",
        streaming: bool = False,
        stopRequested: bool = False;

    params = useParams();
    question_id: str = params["id"];

    # Re-runs when the id changes: going from one question's page to another reuses this component.
    can with [question_id] entry {
        question = None;
        answer = "";
        streaming = False;
        stopRequested = False;
        load();
    }

    async def load {
        question = await get_question(question_id);
        if question is None {
            return;
        }
        answer = question.answer;
        if not question.done {
            start();
        }
    }

    async def start {
        streaming = True;
        stopRequested = False;
        token: any = localStorage.getItem("jac_token");
        resp = await fetch("/function/stream_answer", {
            "method": "POST",
            "headers": {"Content-Type": "application/json", "Authorization": f"Bearer {token}"},
            "body": JSON.stringify({"question_id": question_id})
        });
        reader = resp.body.getReader();
        decoder = new(TextDecoder);
        nl = chr(10);
        buf = "";
        acc = answer;
        feeding = True;
        while feeding {
            if stopRequested {
                feeding = False;
                continue;
            }
            part = await reader.read();
            if part.done {
                feeding = False;
                continue;
            }
            buf = buf + decoder.decode(part.value, {"stream": True});
            frames = buf.split(nl + nl);
            buf = frames.pop();
            for frame in frames {
                for line in frame.split(nl) {
                    if line.startswith("data: ") and not frame.startswith("event:") {
                        acc = acc + str(JSON.parse(line[6:]));
                        answer = acc;
                    }
                }
            }
        }
        streaming = False;
        if stopRequested {
            await save_answer(question_id, answer, False);
        } else {
            await save_answer(question_id, answer, True);
        }
    }

    async def stop {
        stopRequested = True;
    }

    <div>
        <Link to="/questions">All questions</Link>
        <h1>{question.text if question else ""}</h1>
        <p>{answer}</p>
        {<button onClick={lambda { stop(); }}>Stop</button> if streaming else None}
    </div>
}
