import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, get_note }

obj Insight {
    has summary: str;
    has tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm: MockLLM = MockLLM(
    outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"])] * 20
);

glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer."] * 20);

def _summarize_note(title: str, body: str) -> Insight by insight_llm();
sem _summarize_note = "Summarize one note and suggest tags.";
sem _summarize_note.title = "The note's title.";
sem _summarize_note.body = "The note's body.";

def:protect note_insight(note_id: str) -> Insight | None {
    note = get_note(note_id);
    if note is None {
        return None;
    }
    try {
        return _summarize_note(note.title, note.body);
    } except OutputConversionError {
        return None;
    }
}

def find_notes(word: str) -> list[str] {
    needle = word.lower();
    matches: list[str] = [];
    for n in [root-->][?:Note] {
        if needle in n.title.lower() or needle in n.body.lower() {
            matches.append(n.title);
        }
    }
    matches.sort(key=lambda (t: str) { t.lower(); });
    return matches;
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for.";

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
sem ask.question = "The question to answer.";
