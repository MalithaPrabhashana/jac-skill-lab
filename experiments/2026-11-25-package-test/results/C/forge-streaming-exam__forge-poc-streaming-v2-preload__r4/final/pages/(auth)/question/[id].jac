import from "@jac/runtime" { Link, useParams }
import from store { Question, get_question, save_answer, stream_answer }

def:pub QuestionPage -> JsxPage {
    has question: Question | None = None,
        answer_text: str = "",
        is_streaming: bool = False,
        error: str = "";

    params = useParams();
    question_id: str = params["id"];

    can with [question_id] entry { load(); }

    async def load {
        question = await get_question(question_id);
        if question is None {
            error = "Question not found";
            return;
        }
        answer_text = question.answer;
    }

    async def start_streaming {
        if is_streaming { return; }

        is_streaming = True;
        error = "";
        answer_text = "";

        payload = {"question_id": question_id};
        response = await fetch("/function/stream_answer", {
            "method": "POST",
            "headers": {"Content-Type": "application/json"},
            "body": JSON.stringify(payload)
        });

        if not response.ok {
            error = "Failed to get answer";
            is_streaming = False;
            return;
        }

        reader = response.body.getReader();
        decoder = TextDecoder();

        while True {
            result = await reader.read();
            if result["done"] {
                break;
            }

            chunk = decoder.decode(result["value"], {"stream": True});
            lines = chunk.split("\n");

            for line in lines {
                if line.startswith("data: ") {
                    data_str = line[6:];
                    if data_str != "[DONE]" {
                        answer_text = answer_text + String(JSON.parse(data_str));
                    }
                }
            }
        }

        await save_answer(question_id, answer_text);
        if question {
            question.answer = answer_text;
        }
        is_streaming = False;
    }

    <div class="container">
        <Link to="/" class="back-link">← Back to Questions</Link>

        {question and <div>
            <div class="card">
                <h1>{question.text}</h1>
            </div>

            <div class="card">
                <div class="button-row">
                    <h2>Answer</h2>
                    {not answer_text and not is_streaming and <button onClick={lambda { start_streaming(); }} class="btn-success">
                        Generate Answer
                    </button>}
                </div>

                {is_streaming and <div class="streaming-indicator">⏳ Generating answer...</div>}

                <div class="answer-display">
                    {answer_text}
                </div>

                {error and <p class="error">{error}</p>}
            </div>
        </div>}

        {not question and not error and <div class="text-center">
            <p class="text-muted">Loading...</p>
        </div>}

        {error and not question and <div class="card error">
            {error}
        </div>}
    </div>
}
