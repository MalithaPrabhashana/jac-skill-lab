import from main { save_question, list_questions, ask_question }

def:pub HomePage -> JsxPage {
    has questions: list[dict[str, any]] = [],
        currentQuestion: str = "",
        currentAnswer: str = "",
        isStreaming: bool = False,
        currentQuestionId: str | None = None,
        displayedText: str = "",
        charIndex: int = 0;

    async def loadQuestions {
        qlist = await list_questions();
        questions = qlist;
    }

    can with [] entry {
        loadQuestions();
    }

    async def animateAnswer {
        charIndex = 0;
        while charIndex < len(currentAnswer) {
            charIndex = charIndex + 1;
            displayedText = currentAnswer[:charIndex];
        }
    }

    async def askQuestion {
        if currentQuestion.strip() == "" {
            return;
        }

        isStreaming = True;
        currentAnswer = "";
        displayedText = "";
        charIndex = 0;
        
        has userQuestion: str = currentQuestion;
        
        try {
            # Save the question first
            saved = await save_question(userQuestion);
            currentQuestionId = saved["id"];
            
            # Get the answer from OpenAI
            response = await ask_question(currentQuestionId, userQuestion);
            
            if response["success"] {
                currentAnswer = response["answer"];
                # Animate the display
                await animateAnswer();
            } else {
                currentAnswer = response["answer"];
                displayedText = currentAnswer;
            }
        } except error {
            currentAnswer = f"Error: {str(error)}";
            displayedText = currentAnswer;
        } finally {
            isStreaming = False;
            currentQuestion = "";
            await loadQuestions();
        }
    }

    def stopStreaming {
        isStreaming = False;
        displayedText = currentAnswer;
    }

    <div>
        <h1>Study Stream</h1>
        
        <div style={{"marginBottom": "30px"}}>
            <textarea
                placeholder="Ask anything..."
                value={currentQuestion}
                onChange={lambda (e: ChangeEvent) { currentQuestion = e.target.value; }}
                disabled={isStreaming}
                style={{
                    "width": "100%",
                    "minHeight": "100px",
                    "padding": "10px",
                    "fontSize": "16px",
                    "boxSizing": "border-box",
                    "borderRadius": "4px",
                    "border": "1px solid #ccc"
                }}
            />
            
            <div style={{"marginTop": "10px", "display": "flex", "gap": "10px"}}>
                <button
                    onClick={lambda { askQuestion(); }}
                    disabled={isStreaming or currentQuestion.strip() == ""}
                    style={{
                        "padding": "10px 20px",
                        "fontSize": "16px",
                        "backgroundColor": "#0066cc",
                        "color": "white",
                        "border": "none",
                        "borderRadius": "4px",
                        "cursor": "pointer"
                    }}
                >
                    Ask
                </button>
                {isStreaming and <button
                    onClick={lambda { stopStreaming(); }}
                    style={{
                        "padding": "10px 20px",
                        "fontSize": "16px",
                        "backgroundColor": "#ff6b6b",
                        "color": "white",
                        "border": "none",
                        "borderRadius": "4px",
                        "cursor": "pointer"
                    }}
                >
                    Stop
                </button>}
            </div>
        </div>

        {displayedText and <div style={{"marginBottom": "30px", "padding": "20px", "backgroundColor": "#f5f5f5", "borderRadius": "8px"}}>
            <h2>Answer</h2>
            <div style={{"whiteSpace": "preWrap", "lineHeight": "1.6", "fontFamily": "monospace"}}>
                {displayedText}
            </div>
        </div>}

        {len(questions) > 0 and <div style={{"paddingTop": "20px", "borderTop": "1px solid #ccc"}}>
            <h2>Your Questions</h2>
            <ul style={{"listStyle": "none", "padding": 0}}>
                {[<li style={{"marginBottom": "8px", "paddingBottom": "8px", "borderBottom": "1px solid #eee"}}>
                    <div style={{"fontWeight": "bold"}}>{q["text"]}</div>
                    <div style={{"fontSize": "0.85em", "color": "#666"}}>{q["created_at"]}</div>
                </li> for q in questions]}
            </ul>
        </div>}
    </div>
}
