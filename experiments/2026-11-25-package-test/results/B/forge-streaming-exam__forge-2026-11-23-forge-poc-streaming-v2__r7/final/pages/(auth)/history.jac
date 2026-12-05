import from "@jac/runtime" { Link }
import from store { Question, list_questions, delete_question }

def:pub HistoryPage -> JsxPage {
    has questions: list[Question] = [];

    can with entry { load(); }

    async def load {
        questions = await list_questions();
    }

    async def deleteQuestion(qid: str) {
        ok: bool = False;
        ok = await delete_question(qid);
        if ok {
            await load();
        }
    }

    <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px"}}>
        <h2>Question History</h2>

        {len(questions) == 0 and <p style={{"color": "#666"}}>No questions yet. <Link to="/" style={{"color": "#0066cc"}}>Ask a question</Link> to get started.</p>}

        {len(questions) > 0 and <div>
            <table style={{"width": "100%", "borderCollapse": "collapse"}}>
                <thead>
                    <tr style={{"borderBottom": "2px solid #ddd"}}>
                        <th style={{"textAlign": "left", "padding": "12px", "fontWeight": "600"}}>Question</th>
                        <th style={{"textAlign": "left", "padding": "12px", "fontWeight": "600", "width": "150px"}}>Date</th>
                        <th style={{"textAlign": "left", "padding": "12px", "fontWeight": "600", "width": "100px"}}>Status</th>
                        <th style={{"textAlign": "right", "padding": "12px", "fontWeight": "600", "width": "120px"}}>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    {[
                        <tr key={jid(q)} style={{"borderBottom": "1px solid #eee"}}>
                            <td style={{"padding": "12px"}}>
                                <Link to={f"/view/{jid(q)}"} style={{"textDecoration": "none", "color": "#0066cc"}}>
                                    {q.question[0:60]}{len(q.question) > 60 and "..." or ""}
                                </Link>
                            </td>
                            <td style={{"padding": "12px", "fontSize": "0.9em", "color": "#666"}}>
                                {str(q.created).split(".")[0] if q.created else ""}
                            </td>
                            <td style={{"padding": "12px"}}>
                                <span style={{"fontSize": "0.85em", "padding": "4px 8px", "backgroundColor": q.completed and "#d4edda" or "#fff3cd", "borderRadius": "3px"}}>
                                    {q.completed and "Done" or "Pending"}
                                </span>
                            </td>
                            <td style={{"padding": "12px", "textAlign": "right"}}>
                                <button onClick={lambda { deleteQuestion(jid(q)); }} style={{"padding": "5px 10px", "backgroundColor": "#ff6b6b", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer", "fontSize": "0.9em"}}>Delete</button>
                            </td>
                        </tr>
                        for q in questions
                    ]}
                </tbody>
            </table>
        </div>}
    </div>
}
