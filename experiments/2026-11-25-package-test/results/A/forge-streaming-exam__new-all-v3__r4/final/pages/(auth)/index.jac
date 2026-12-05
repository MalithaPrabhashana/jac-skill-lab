import from "@jac/runtime" { useEffect }
import from "react" { useRef }
import type from "react" { FormEvent, ChangeEvent }
import from store { Question, add_question, get_questions, get_question, update_answer, get_answer }

def:pub IndexPage -> JsxPage {
    has questions: list[Question] = [],
        currentQuestion: Question | None = None,
        displayText: str = "",
        isLoading: bool = False,
        isStopped: bool = False,
        newQuestion: str = "",
        error: str = "";

    animationIdRef = useRef(None);

    can with entry { load(); }

    async def load {
        questions = await get_questions();
        currentQuestion = None;
        displayText = "";
        isStopped = False;
    }

    async def doSubmit {
        if not newQuestion.strip() {
            error = "Please enter a question";
            return;
        }

        error = "";
        isLoading = True;
        isStopped = False;
        displayText = "";

        q: Question | None = None;
        q = await add_question(newQuestion);

        if q is None {
            error = "Failed to create question";
            isLoading = False;
            return;
        }

        currentQuestion = q;
        answer: str = "";
        answer = await get_answer(newQuestion);

        await update_answer(jid(q), answer);

        startAnimation(answer);
        newQuestion = "";
        await load();
    }

    def stopAnimation {
        isStopped = True;
        if animationIdRef.current is not None {
            cancelAnimationFrame(animationIdRef.current);
            animationIdRef.current = None;
        }
    }

    def startAnimation(text: str) {
        isStopped = False;
        displayText = "";
        charIndex: int = 0;

        def animate {
            if isStopped or charIndex >= len(text) {
                isLoading = False;
                return;
            }
            displayText = text[:charIndex + 1];
            charIndex = charIndex + 1;
            animationIdRef.current = requestAnimationFrame(animate);
        }

        animationIdRef.current = requestAnimationFrame(animate);
    }

    async def openQuestion(q: Question) {
        currentQuestion = q;
        displayText = q.answer;
        isStopped = True;
    }

    <div style={{"display": "flex", "gap": "2rem", "maxWidth": "1200px", "margin": "0 auto"}}>
        <div style={{"flex": "1"}}>
            <h1>Ask Me Anything</h1>

            <div style={{"marginBottom": "2rem"}}>
                <div style={{"marginBottom": "1rem"}}>
                    <textarea
                        placeholder="Ask a question..."
                        value={newQuestion}
                        disabled={isLoading}
                        onChange={lambda (e: any) { newQuestion = e.target.value; }}
                        style={{"width": "100%", "minHeight": "100px", "padding": "0.75rem", "borderRadius": "4px", "border": "1px solid #ddd", "fontSize": "1rem", "fontFamily": "inherit", "boxSizing": "border-box"}}
                    />
                </div>

                {error and <p style={{"color": "#dc3545", "marginBottom": "1rem"}}>{error}</p>}

                <div style={{"display": "flex", "gap": "1rem"}}>
                    <button
                        type="button"
                        onClick={lambda { doSubmit(); }}
                        disabled={isLoading}
                        style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}
                    >
                        {<>Getting Answer...</> if isLoading else <>Ask</>}
                    </button>

                    {isLoading and <button
                        type="button"
                        onClick={lambda { stopAnimation(); }}
                        style={{"padding": "0.75rem 1.5rem", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "1rem"}}
                    >
                        Stop
                    </button>}
                </div>
            </div>

            {(displayText or currentQuestion is not None) and <div style={{"backgroundColor": "#f9f9f9", "padding": "1.5rem", "borderRadius": "8px", "border": "1px solid #eee", "minHeight": "200px"}}>
                <h2>{<>{currentQuestion.text}</> if currentQuestion is not None else <>Answer</>}</h2>
                <div style={{"fontSize": "1.1rem", "lineHeight": "1.6", "whiteSpace": "pre-wrap"}}>
                    {displayText}
                </div>
                {(isLoading or (displayText and not isStopped)) and <span style={{"display": "inline-block", "animation": "blink 1s infinite", "marginLeft": "4px"}}>|</span>}
            </div>}
        </div>

        <div style={{"width": "300px"}}>
            <h2>Your Questions</h2>
            <div style={{"maxHeight": "calc(100vh - 300px)", "overflowY": "auto"}}>
                {len(questions) == 0 and <p style={{"color": "#999"}}>No questions yet. Ask one to get started!</p>}
                {[
                    <div
                        key={jid(q)}
                        onClick={lambda { openQuestion(q); }}
                        style={{"padding": "1rem", "marginBottom": "0.5rem", "backgroundColor": (currentQuestion is not None and jid(currentQuestion) == jid(q)) and "#e3f2fd" or "#f9f9f9", "borderRadius": "4px", "border": "1px solid #ddd", "cursor": "pointer", "borderLeft": (currentQuestion is not None and jid(currentQuestion) == jid(q)) and "4px solid #007bff" or "4px solid transparent", "transition": "all 0.2s"}}
                    >
                        <p style={{"margin": "0 0 0.5rem 0", "fontWeight": "500", "color": "#333"}}>{q.text if len(q.text) <= 60 else q.text[:60] + "..."}</p>
                        <p style={{"margin": "0", "fontSize": "0.9rem", "color": "#999"}}>{len(q.answer)} chars</p>
                    </div>
                    for q in reversed(questions)
                ]}
            </div>
        </div>

        <style>{"""
            @keyframes blink {
                0%, 50% { opacity: 1; }
                51%, 100% { opacity: 0; }
            }
        """}</style>
    </div>
}
