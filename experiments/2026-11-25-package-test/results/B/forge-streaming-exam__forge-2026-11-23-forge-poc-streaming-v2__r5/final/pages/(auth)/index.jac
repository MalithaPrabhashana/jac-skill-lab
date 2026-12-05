def:pub HomePage -> JsxPage {
    has currentQuestion: str = "";
    has streaming: str = "";
    has isStreaming: bool = False;

    <div style={{ padding: "2rem", backgroundColor: "#f5f5f5", minHeight: "calc(100vh - 60px)" }}>
        <div style={{ maxWidth: "900px", margin: "0 auto" }}>
            <h1 style={{ color: "#2c3e50", marginBottom: "2rem" }}>Study Helper</h1>

            <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 4px rgba(0,0,0,0.1)" }}>
                <div style={{ marginBottom: "1.5rem" }}>
                    <label style={{ display: "block", marginBottom: "0.5rem", color: "#2c3e50", fontWeight: "bold" }}>Ask a Question</label>
                    <div style={{ display: "flex", gap: "0.5rem" }}>
                        <textarea
                            placeholder="Type your question here..."
                            value={currentQuestion}
                            onChange={lambda (e: ChangeEvent) { currentQuestion = e.target.value; }}
                            disabled={isStreaming}
                            style={{
                                flex: 1,
                                padding: "1rem",
                                fontSize: "1rem",
                                border: "1px solid #bdc3c7",
                                borderRadius: "4px",
                                fontFamily: "inherit",
                                minHeight: "80px"
                            }}
                        />
                    </div>
                </div>

                <div style={{ display: "flex", gap: "0.5rem", marginBottom: "2rem" }}>
                    <button
                        onClick={lambda {
                            if len(currentQuestion) > 0 and not isStreaming {
                                isStreaming = True;
                                streaming = "";
                                fetch("/function/ask_question", {
                                    "method": "POST",
                                    "headers": {"Content-Type": "application/json"},
                                    "body": JSON.stringify({"question": currentQuestion})
                                }).then(lambda (resp: any) {
                                    if resp.ok and resp.body {
                                        reader = resp.body.getReader();
                                        decoder = TextDecoder();
                                        buffer: str = "";
                                        def read_stream {
                                            reader.read().then(lambda (result: any) {
                                                if result["done"] or not isStreaming {
                                                    isStreaming = False;
                                                    currentQuestion = "";
                                                    return;
                                                }
                                                chunk = decoder.decode(result["value"], {"stream": True});
                                                buffer = buffer + chunk;
                                                lines = buffer.split("\n");
                                                buffer = lines[-1];
                                                for line in lines[:-1] {
                                                    if line.strip() == "" {
                                                        continue;
                                                    }
                                                    if line.startswith("data: ") {
                                                        data_str = line[6:].strip();
                                                        if data_str != "{}" {
                                                            word = JSON.parse(data_str);
                                                            if isinstance(word, str) {
                                                                streaming = streaming + word;
                                                            }
                                                        }
                                                    }
                                                }
                                                read_stream();
                                            });
                                        }
                                        read_stream();
                                    }
                                });
                            }
                        }}
                        disabled={isStreaming or len(currentQuestion) == 0}
                        style={{
                            padding: "1rem 2rem",
                            backgroundColor: isStreaming or len(currentQuestion) == 0 ? "#bdc3c7" : "#3498db",
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: isStreaming or len(currentQuestion) == 0 ? "default" : "pointer",
                            opacity: isStreaming or len(currentQuestion) == 0 ? 0.6 : 1,
                            fontSize: "1rem",
                            fontWeight: "bold"
                        }}
                    >
                        Ask
                    </button>

                    {isStreaming and <button
                        onClick={lambda { isStreaming = False; }}
                        style={{
                            padding: "1rem 2rem",
                            backgroundColor: "#e74c3c",
                            color: "white",
                            border: "none",
                            borderRadius: "4px",
                            cursor: "pointer",
                            fontSize: "1rem",
                            fontWeight: "bold"
                        }}
                    >
                        Stop
                    </button>}
                </div>

                {streaming or isStreaming and <div>
                    <label style={{ display: "block", marginBottom: "0.5rem", color: "#2c3e50", fontWeight: "bold" }}>Answer</label>
                    <div style={{
                        backgroundColor: "#f9f9f9",
                        padding: "1.5rem",
                        borderRadius: "4px",
                        border: "1px solid #e0e0e0",
                        minHeight: "200px",
                        maxHeight: "500px",
                        overflowY: "auto",
                        whiteSpace: "pre-wrap",
                        wordWrap: "break-word",
                        lineHeight: "1.6",
                        fontFamily: "monospace"
                    }}>
                        {streaming}
                        {isStreaming and <span style={{ opacity: 0.5 }}>▌</span>}
                    </div>
                </div>}
            </div>
        </div>
    </div>
}
