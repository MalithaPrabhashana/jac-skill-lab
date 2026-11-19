import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, get_note }

obj Insight {
    has summary: str,
        tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(outputs=[
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
    Insight(summary="A demo summary.", tags=["demo", "notes"]),
]);

glob ask_llm = MockLLM(outputs=[
    "A demo answer.", "A demo answer.", "A demo answer.", "A demo answer.",
    "A demo answer.", "A demo answer.", "A demo answer.", "A demo answer.",
    "A demo answer.", "A demo answer.", "A demo answer.", "A demo answer.",
    "A demo answer.", "A demo answer.", "A demo answer.", "A demo answer.",
    "A demo answer.", "A demo answer.", "A demo answer.", "A demo answer.",
]);

def summarize_note(title: str, body: str) -> Insight by insight_llm();
sem summarize_note = "Summarize one note and suggest tags.";

def:protect note_insight(note_id: str) -> Insight | None {
    nv = get_note(note_id);
    if nv is None {
        return None;
    }
    try {
        return summarize_note(nv.title, nv.body);
    } except OutputConversionError {
        return None;
    }
}

def find_notes(word: str) -> list[str] {
    w = word.lower();
    titles = [
        n.title for n in [root -->][?:Note]
        if w in n.title.lower() or w in n.body.lower()
    ];
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
