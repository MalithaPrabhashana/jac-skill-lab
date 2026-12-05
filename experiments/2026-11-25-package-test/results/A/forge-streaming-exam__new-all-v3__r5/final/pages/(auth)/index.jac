import from "@jac/runtime" { useParams }
import from store { Question, add_question, get_questions, update_question, get_question, stream_answer }

def:pub HomePage -> JsxPage {
    has questions: list[Question] = [],
        query: str = "",
        current_question: Question | None = None,
        is_loading: bool = False,
        error: str = "",
        display_mode: str = "ask";

    can with entry { load_questions(); }

    async def load_questions {
        questions = await get_questions();
        current_question = None;
    }

    async def handle_submit(e: FormEvent) {
        e.preventDefault();
        if not query.strip() {
            error = "Please enter a question";
            return;
        }
        
        error = "";
        is_loading = True;
        saved_query = query;
        
        created_q: Question | None = None;
        created_q = await add_question(query);
        
        if created_q is None {
            error = "Failed to create question";
            is_loading = False;
            return;
        }
        
        current_question = created_q;
        display_mode = "answering";
        query = "";
        
        answer: str = "";
        answer = await stream_answer(jid(created_q), saved_query);
        
        updated: bool = False;
        updated = await update_question(jid(created_q), answer);
        
        is_loading = False;
        await load_questions();
    }

    async def view_question(q: Question) {
        current_question = q;
        display_mode = "viewing";
    }

    async def back_to_list {
        current_question = None;
        query = "";
        display_mode = "ask";
        await load_questions();
    }

    saved_query = "";
    button_color = "#0066cc";
    if is_loading {
        button_color = "#ccc";
    }

    <div>
        {display_mode == "ask" and <div>
            <h2>Ask a Question</h2>
            <form onSubmit={handle_submit}>
                <textarea 
                    placeholder="What would you like to know?" 
                    value={query}
                    onChange={lambda (e: ChangeEvent) { query = e.target.value; }}
                    style={{"width": "100%", "padding": "12px", "borderRadius": "4px", "border": "1px solid #ddd", "fontSize": "14px", "fontFamily": "system-ui, sans-serif", "minHeight": "100px", "resize": "vertical", "boxSizing": "border-box"}}
                />
                {error and <p style={{"color": "#d32f2f", "marginTop": "10px"}}>{error}</p>}
                <button 
                    type="submit" 
                    disabled={is_loading}
                    style={{"marginTop": "12px", "padding": "10px 20px", "backgroundColor": button_color, "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "14px", "fontWeight": "bold"}}
                >
                    {is_loading and "Getting answer..."}
                    {not is_loading and "Ask"}
                </button>
            </form>

            <h2 style={{"marginTop": "40px"}}>Previous Questions</h2>
            {len(questions) == 0 and <p style={{"color": "#666"}}>No questions yet. Ask your first question above!</p>}
            <div style={{"display": "flex", "flexDirection": "column", "gap": "10px"}}>
                {[
                    <div 
                        key={jid(q)}
                        onClick={lambda { view_question(q); }}
                        style={{"padding": "15px", "backgroundColor": "#f5f5f5", "borderRadius": "4px", "cursor": "pointer", "borderLeft": "4px solid blue"}}
                    >
                        <p style={{"margin": "0 0 8px 0", "fontWeight": "bold", "color": "#333"}}>{q.query}</p>
                        <p style={{"margin": "0", "fontSize": "12px", "color": "#666"}}>
                            {q.answer[:100]}
                            {len(q.answer) > 100 and "..."}
                        </p>
                    </div>
                    for q in questions
                ]}
            </div>
        </div>}

        {display_mode != "ask" and current_question and <div>
            <button 
                onClick={lambda { back_to_list(); }}
                style={{"padding": "8px 16px", "backgroundColor": "#f0f0f0", "border": "1px solid #ccc", "borderRadius": "4px", "cursor": "pointer", "marginBottom": "20px"}}
            >Back</button>

            <h2>{current_question.query}</h2>
            
            <div style={{"backgroundColor": "#f9f9f9", "padding": "20px", "borderRadius": "4px", "minHeight": "200px", "lineHeight": "1.6", "whiteSpace": "pre-wrap"}}>
                {current_question.answer}
                {is_loading and "Thinking..."}
            </div>
        </div>}
    </div>
}
