import from "@jac/runtime" { Link, useParams }
import from store { Question, get_question, ask }

def:pub QuestionPage -> JsxPage {
    has question: Question | None = None,
        answer: str = "",
        loading: bool = False,
        error: str = "";

    params = useParams();
    questionId: str = params["id"];

    can with [questionId] entry { load(); }

    async def load {
        question = await get_question(questionId);
        if question {
            answer = question.answer;
        }
    }

    async def getAnswer {
        if not question { return; }
        loading = True;
        error = "";
        try {
            result: str = await ask(questionId, question.text);
            answer = result;
            await load();
        } except Exception as e {
            error = "Error generating answer: " + str(e);
        } finally {
            loading = False;
        }
    }

    <div>
        {question and <>
            <Link to="/" style={{"color": "#0066cc", "textDecoration": "none"}}>
                ← Back to questions
            </Link>
            <h2 style={{"marginTop": "20px"}}>{question.text}</h2>
            {not answer and not loading and <button onClick={lambda { getAnswer(); }}
                style={{"padding": "8px 15px", "cursor": "pointer", "marginBottom": "20px", "backgroundColor": "#0066cc", "color": "white", "border": "none", "borderRadius": "4px"}}>
                Get Answer
            </button>}
            {loading and <div style={{"marginBottom": "20px", "color": "#666"}}>
                Generating answer...
            </div>}
            {error and <div style={{"padding": "10px", "backgroundColor": "#ffe6e6", "color": "#cc0000", "borderRadius": "4px", "marginBottom": "20px"}}>
                {error}
            </div>}
            {answer and <div style={{"padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "4px", "marginTop": "15px", "lineHeight": "1.6", "whiteSpace": "preWrap"}}>
                {answer}
            </div>}
        </>}
        {not question and <>
            <p>Question not found.</p>
            <Link to="/" style={{"color": "#0066cc", "textDecoration": "none"}}>
                Back to questions
            </Link>
        </>}
    </div>
}
