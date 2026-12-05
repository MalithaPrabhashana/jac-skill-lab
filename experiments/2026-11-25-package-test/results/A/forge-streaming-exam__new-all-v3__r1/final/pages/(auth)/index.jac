import from "@jac/runtime" {
    Link,
    useState,
    useEffect,
    useRef,
    ChangeEvent
}

import from main { add_question, get_questions, get_answer }

def:pub HomePage -> JsxPage {
    has questions: list[dict[str, any]] = [],
        currentQuestion: str = "",
        isAsking: bool = False,
        currentAnswer: str = "";

    can with [0] entry {
        load_questions();
    }

    async def load_questions {
        questions = await get_questions();
    }

    async def handle_ask {
        if currentQuestion.strip() == "" {
            return;
        }
        isAsking = True;
        q = await add_question(currentQuestion);
        questions.append(q);
        answer_text: str = currentQuestion;
        currentQuestion = "";
        answer: str = await get_answer(answer_text);
        currentAnswer = answer;
        isAsking = False;
    }

    <div style={{"maxWidth": "1200px", "margin": "0 auto", "padding": "2rem"}}>
        <div style={{"display": "grid", "gridTemplateColumns": "1fr 350px", "gap": "2rem"}}>
            <div>
                <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px", "marginBottom": "2rem"}}>
                    <h2 style={{"marginBottom": "1rem", "color": "#2c3e50"}}>Ask a Question</h2>
                    <textarea
                        placeholder="What do you want to learn about?"
                        value={currentQuestion}
                        onChange={lambda (e: ChangeEvent) { currentQuestion = e.target.value; }}
                        style={{"width": "100%", "padding": "1rem", "border": "1px solid #bdc3c7", "borderRadius": "4px", "minHeight": "100px", "boxSizing": "border-box"}}
                    />
                    <button
                        onClick={lambda { handle_ask(); }}
                        style={{"marginTop": "1rem", "padding": "0.75rem 1.5rem", "backgroundColor": "#3498db", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}
                    >
                        Ask
                    </button>
                </div>

                {currentAnswer and <div style={{"backgroundColor": "white", "padding": "2rem", "borderRadius": "8px"}}>
                    <h2 style={{"marginBottom": "1rem"}}>Answer</h2>
                    <p style={{"whiteSpace": "pre-wrap"}}>
                        {currentAnswer}
                    </p>
                </div>}
            </div>

            <div>
                <div style={{"backgroundColor": "white", "padding": "1.5rem", "borderRadius": "8px"}}>
                    <h3>📋 History</h3>
                    {for q in questions {
                        <div
                            onClick={lambda { currentAnswer = q["answer"]; }}
                            style={{"padding": "1rem", "borderBottom": "1px solid #ecf0f1", "cursor": "pointer"}}
                        >
                            <p style={{"margin": "0", "fontSize": "0.9rem"}}>
                                {q["text"]}
                            </p>
                        </div>
                    }}
                </div>
            </div>
        </div>
    </div>
}
