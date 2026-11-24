import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { get_question, Question }

def:pub QuestionPage -> JsxPage {
    has question: Question | None = None;
    has loading: bool = True;
    params = useParams();
    question_id: str = params["id"];

    can with [question_id] entry { load(); }

    async def load {
        loading = True;
        question = await get_question(question_id);
        loading = False;
    }

    <div>
        <Link to="/" style={{"color": "#0066cc", "textDecoration": "none", "marginBottom": "20px", "display": "inline-block"}}>← Back to questions</Link>

        {loading and <p>Loading...</p>}

        {not loading and question and (
            <div>
                <h2>{question.text}</h2>
                <div style={{"backgroundColor": "#f5f5f5", "border": "1px solid #ddd", "borderRadius": "4px", "padding": "15px", "lineHeight": "1.6", "marginTop": "20px"}}>
                    <p>{question.answer or "(No answer yet)"}</p>
                </div>
            </div>
        )}

        {not loading and not question and (
            <div>
                <p style={{"color": "red"}}>Question not found.</p>
            </div>
        )}
    </div>
}
