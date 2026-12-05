import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Question, get_question, delete_question }

def:pub ViewPage -> JsxPage {
    has question: Question | None = None,
        error: str = "";

    params = useParams();
    qid: str = params["id"];
    nav = useNavigate();

    can with [qid] entry { load(); }

    async def load {
        question = await get_question(qid);
        if question is None {
            error = "Question not found";
        }
    }

    async def deleteQuestion {
        ok: bool = False;
        ok = await delete_question(qid);
        if ok {
            nav("/");
        } else {
            error = "Failed to delete question";
        }
    }

    <div>
        {error and <div style={{"padding": "20px"}}>
            <p style={{"color": "red"}}>{error}</p>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc"}}>Back to home</Link>
        </div>}

        {question and <div style={{"padding": "20px", "maxWidth": "900px", "margin": "0 auto"}}>
            <Link to="/" style={{"textDecoration": "none", "color": "#0066cc", "marginBottom": "20px", "display": "inline-block"}}>← Back</Link>

            <div style={{"marginBottom": "30px"}}>
                <h2 style={{"marginBottom": "10px"}}>Question</h2>
                <div style={{"backgroundColor": "#f9f9f9", "padding": "15px", "borderRadius": "5px", "lineHeight": "1.6", "whiteSpace": "preWrap"}}>
                    {question.question}
                </div>
                <div style={{"fontSize": "0.85em", "color": "#666", "marginTop": "10px"}}>
                    Asked at {str(question.created).split(".")[0] if question.created else ""}
                </div>
            </div>

            <div style={{"marginBottom": "30px"}}>
                <h2 style={{"marginBottom": "10px"}}>Answer</h2>
                {question.completed and <div style={{"backgroundColor": "#fafafa", "padding": "15px", "borderRadius": "5px", "lineHeight": "1.8", "whiteSpace": "preWrap"}}>
                    {question.answer}
                </div>}
                {not question.completed and <p style={{"color": "#666"}}>Generating answer...</p>}
            </div>

            <button onClick={lambda { deleteQuestion(); }} style={{"padding": "10px 15px", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "5px", "cursor": "pointer"}}>Delete</button>
        </div>}
    </div>
}
