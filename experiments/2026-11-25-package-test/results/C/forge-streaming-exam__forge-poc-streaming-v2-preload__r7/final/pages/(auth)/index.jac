import from store { Question, add_question, list_questions, get_question, update_answer, generate_and_save_answer }

def:pub HomePage -> JsxPage {
    has questions: list[Question] = [],
        selectedQuestionId: str = "",
        selectedQuestion: Question | None = None,
        newText: str = "",
        answerText: str = "",
        streaming: bool = False,
        error: str = "";


    can with entry { load(); }

    async def load {
        questions = await list_questions();
    }

    async def askQuestion(e: FormEvent) {
        e.preventDefault();
        if not newText.strip() {
            error = "Please enter a question";
            return;
        }

        made: Question | None = None;
        made = await add_question(newText);
        if made is None {
            error = "Failed to create question";
            return;
        }

        error = "";
        newText = "";
        answerText = "";
        selectedQuestionId = jid(made);
        selectedQuestion = made;
        await load();
        await generateAnswer(jid(made));
    }

    async def generateAnswer(qid: str) {
        streaming = True;

        answerText = await generate_and_save_answer(qid);
        if selectedQuestion is not None {
            selectedQuestion.answer = answerText;
        }

        streaming = False;
    }

    async def selectQuestion(qid: str) {
        selectedQuestionId = qid;
        q = await get_question(qid);
        selectedQuestion = q;
        answerText = q.answer if q else "";
    }

    <div style={{ "display": "flex", "height": "100%", "gap": "1rem", "padding": "1rem" }}>
        <aside style={{ "width": "250px", "borderRight": "1px solid #ddd", "overflowY": "auto" }}>
            <h3 style={{ "marginTop": "0" }}>Your Questions</h3>
            {questions and <ul style={{ "listStyle": "none", "padding": "0", "margin": "0" }}> {[
                <li key={jid(q)} style={{ "marginBottom": "0.5rem" }}>
                    <button
                        onClick={lambda { selectQuestion(jid(q)); }}
                        style={{
                            "width": "100%",
                            "textAlign": "left",
                            "padding": "0.5rem",
                            "border": ("2px solid #2196F3" if jid(q) == selectedQuestionId else "1px solid #ddd"),
                            "borderRadius": "4px",
                            "background": ("#E3F2FD" if jid(q) == selectedQuestionId else "white"),
                            "cursor": "pointer",
                            "overflow": "hidden",
                            "textOverflow": "ellipsis",
                            "whiteSpace": "nowrap"
                        }}
                    >
                        {q.text[0:40]}{len(q.text) > 40 and "..." or ""}
                    </button>
                </li>
                for q in questions
            ]} </ul> or <p style={{ "color": "#999" }}>No questions yet</p>}
        </aside>

        <main style={{ "flex": "1", "display": "flex", "flexDirection": "column" }}>
            <form onSubmit={askQuestion} style={{ "display": "flex", "gap": "0.5rem", "marginBottom": "1rem" }}>
                <input
                    placeholder="Ask your study question..."
                    value={newText}
                    onChange={lambda (e: ChangeEvent) { newText = e.target.value; }}
                    disabled={streaming}
                    style={{ "flex": "1", "padding": "0.5rem", "border": "1px solid #ddd", "borderRadius": "4px", "fontSize": "1rem" }}
                />
                <button
                    type="submit"
                    disabled={streaming}
                    style={{ "background": "#4CAF50", "color": "white", "border": "none", "padding": "0.5rem 1rem", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem" }}
                >
                    Ask
                </button>
            </form>

            {error and <p style={{ "color": "red" }}>{error}</p>}

            <div style={{ "flex": "1", "background": "#f9f9f9", "border": "1px solid #ddd", "borderRadius": "4px", "padding": "1rem", "overflowY": "auto", "fontSize": "1rem", "lineHeight": "1.6", "whiteSpace": "pre-wrap", "wordWrap": "break-word" }}>
                {answerText or (not streaming and selectedQuestion and not answerText and "No answer yet") or (not selectedQuestion and "Select or ask a question")}
            </div>

            {streaming and <div style={{ "display": "flex", "gap": "0.5rem", "marginTop": "1rem" }}>
                <span style={{ "color": "#666" }}>Generating answer...</span>
            </div>}
        </main>
    </div>
}
