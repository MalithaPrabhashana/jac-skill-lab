def:pub IndexPage -> JsxPage {
    has question: str = "";
    has answer: str = "";
    has isStreaming: bool = False;
    has history: list[dict[str, any]] = [];
    has selectedQuestion: int | None = None;

    can with [] entry {
        load_history();
    }

    async def load_history {
        h: any = None;
        h = await get_history();
        history = h as list[dict[str, any]];
    }

    async def ask_question {
        if not question or question.strip() == "" {
            return;
        }

        isStreaming = True;
        answer = "";
        selectedQuestion = None;

        await add_question(question);
        resp: any = "";
        resp = await stream_answer(question);
        answer = resp as str;

        isStreaming = False;
        await load_history();
    }

    async def stop_streaming {
        isStreaming = False;
    }

    async def view_history_item(index: int) {
        if index >= 0 and index < len(history) {
            selectedQuestion = index;
            question = history[index]["question"];
            answer = history[index]["answer"];
        }
    }

    <div class="app-container">
        <div class="sidebar">
            <h2>History</h2>

            {len(history) == 0 and <p class="empty-message">
                No questions yet. Start learning!
            </p>}

            <div class="history-list">
                {[
                    <button key={item["created_at"]} class="history-item">
                        <div class="item-question">
                            {item["question"][:50]}
                        </div>
                        <div class="item-date">
                            {item["created_at"][:10]}
                        </div>
                    </button>
                    for item in history
                ]}
            </div>
        </div>

        <div class="main-content">
            <div class="input-area">
                <h1>Ask a Question</h1>
                <div class="textarea-wrapper">
                    <textarea
                        value={question}
                        onChange={lambda (e: ChangeEvent) { question = e.target.value; }}
                        onKeyDown={lambda (e: KeyboardEvent) {
                            if (e.ctrlKey or e.metaKey) and e.key == "Enter" and not isStreaming {
                                ask_question();
                            }
                        }}
                        placeholder="Type your question here... (Ctrl+Enter to send)"
                        disabled={isStreaming}
                        class="question-input"
                    />
                </div>

                <div class="button-group">
                    <button
                        onClick={lambda { ask_question(); }}
                        disabled={isStreaming or question.strip() == ""}
                        class="btn btn-primary"
                    >
                        {"Streaming..." if isStreaming else "Ask"}
                    </button>

                    {isStreaming and <button
                        onClick={lambda { stop_streaming(); }}
                        class="btn btn-danger"
                    >
                        Stop
                    </button>}

                    <button
                        onClick={lambda {
                            question = "";
                            answer = "";
                            selectedQuestion = None;
                        }}
                        class="btn btn-secondary"
                    >
                        Clear
                    </button>
                </div>
            </div>

            <div class="answer-area">
                {answer if answer else <div class="empty-answer">
                    Ask a question to get started...
                </div>}
            </div>
        </div>
    </div>
}
