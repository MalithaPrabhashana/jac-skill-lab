import from stdjac { ByEvent, ByEventKind }

def answer(question: str) -> Iterator[ByEvent] by llm();

sem answer = "Answer the question.";

def:pub ask(question: str) -> Iterator[str] {
    for event in answer(question) {
        if event.kind == ByEventKind.TEXT {
            yield event.text;
        }
    }
}
