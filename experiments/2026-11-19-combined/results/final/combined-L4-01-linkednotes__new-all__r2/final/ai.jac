import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, get_note }

obj Insight {
    has summary: str,
        tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def:priv summarize_note(title: str, body: str) -> Insight by insight_llm();
sem summarize_note = "Summarize one note and suggest tags.";
sem summarize_note.title = "The note's title.";
sem summarize_note.body = "The note's body.";

def:protect note_insight(note_id: str) -> Insight | None {
    view = get_note(note_id);
    if view is None {
        return None;
    }
    try {
        return summarize_note(view.title, view.body);
    } except OutputConversionError {
        return None;
    }
}

def:priv find_notes(word: str) -> list[str] {
    w = word.lower();
    matches = [n.title for n in [root -->][?:Note] if w in n.title.lower() or w in n.body.lower()];
    return sorted(matches, key=lambda (t: str) -> str { return t.lower(); });
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for.";

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
sem ask.question = "The question to ask about the user's notes.";
