import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, get_note }

obj Insight {
    has summary: str;
    has tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm: MockLLM = MockLLM(
    outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for _ in range(20)]
);

glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def _summarize_note(title: str, body: str) -> Insight by insight_llm();
sem _summarize_note = "Summarize one note and suggest tags.";
sem _summarize_note.title = "The note's title.";
sem _summarize_note.body = "The note's body text.";

def:protect note_insight(note_id: str) -> Insight | None {
    view = get_note(note_id);
    if view is None {
        return None;
    }
    try {
        return _summarize_note(view.title, view.body);
    } except OutputConversionError {
        return None;
    }
}

def:priv find_notes(word: str) -> list[str] {
    w = word.lower();
    titles = [
        n.title for n in [root -->][?:Note]
        if w in n.title.lower() or w in n.body.lower()
    ];
    titles.sort(key=lambda (t: str) { t.lower(); });
    return titles;
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for, case-insensitive.";

def _answer_question(question: str) -> str by ask_llm(tools=[find_notes]);
sem _answer_question = "Answer a question about the user's notes.";
sem _answer_question.question = "The question to answer.";

def:protect ask(question: str) -> str {
    return _answer_question(question);
}
