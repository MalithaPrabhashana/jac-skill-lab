import from stdjac { ByError, ByEvent, ByEventKind, ByUsage, Message, on_usage }

def lookup(word: str) -> str {
    return word.upper();
}

sem lookup = "Look a word up.";

def chat(message: str, history: list[Message]) -> Iterator[ByEvent] by llm(
    conversation=history, tools=[lookup], system_prompt="Answer in one sentence."
);

sem chat = "Talk with the user.";

glob spent: ByUsage = ByUsage();

with entry {
    on_usage(lambda (used: ByUsage) { spent.add(used) });
    history: list[Message] = [];
    for turn in ["hello", "and again"] {
        try {
            for event in chat(turn, history) {
                if event.kind == ByEventKind.TEXT {
                    print(event.text, end="");
                } elif event.kind == ByEventKind.TOOL_CALL {
                    print(f"[{event.tool} {event.args}]");
                } elif event.kind == ByEventKind.DONE {
                    print();
                }
            }
        } except ByError as e {
            print("could not answer:", e);
        }
    }
    print(len(history), "messages kept,", spent.requests, "requests");
}
