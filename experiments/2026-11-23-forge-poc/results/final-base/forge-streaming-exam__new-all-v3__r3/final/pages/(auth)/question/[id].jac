import from "@jac/runtime" { Link, useParams }
import from main { Question }

def:pub QuestionPage -> JsxPage {
    has question: Question | None = None,
        loading: bool = True;

    params = useParams();
    questionId: str = params["id"];

    can with [questionId] entry {
        loading = True;
        # In a real app, fetch the question from the server
        loading = False;
    }

    <div>
        <Link to="/" style={{"textDecoration": "none", "color": "#0066cc", "marginBottom": "20px", "display": "block"}}>
            ← Back to questions
        </Link>

        {loading and <p>Loading...</p>}
        
        {question and <div>
            <h2>{question.text}</h2>
            <p style={{"fontSize": "0.9em", "color": "#666"}}>
                Asked: {question.created_at}
            </p>
            <div style={{"marginTop": "20px", "padding": "20px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
                <h3>Answer</h3>
                <div style={{"whiteSpace": "preWrap", "lineHeight": "1.6"}}>
                    {question.answer}
                </div>
            </div>
        </div>}
        
        {not loading and not question and <p>Question not found.</p>}
    </div>
}
