import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, get_note }

obj Insight {
    has summary: str,
        tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(outputs=[
    Insight(summary="A demo summary.", tags=["demo", "notes"])
    for _ in range(20)
]);

glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def make_insight(title: str, body: str) -> Insight by insight_llm();
sem make_insight = "Summarize one note and suggest tags.";

def:protect note_insight(note_id: str) -> Insight | None {
    note = get_note(note_id);
    if note is None {
        return None;
    }
    try {
        return make_insight(note.title, note.body);
    } except OutputConversionError {
        return None;
    }
}

def find_notes(word: str) -> list[str] {
    needle = word.lower();
    titles: list[str] = [];
    for n in [root -->][?:Note] {
        if needle in n.title.lower() or needle in n.body.lower() {
            titles.append(n.title);
        }
    }
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
