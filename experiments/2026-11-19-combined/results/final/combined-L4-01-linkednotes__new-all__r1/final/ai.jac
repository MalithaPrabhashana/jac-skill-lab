import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, get_note }

obj Insight {
    has summary: str,
        tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for i in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for i in range(20)]);

def _insight_for(title: str, body: str) -> Insight by insight_llm();
sem _insight_for = "Summarize one note and suggest tags.";
sem _insight_for.title = "The note's title.";
sem _insight_for.body = "The note's body.";

def:protect note_insight(note_id: str) -> Insight | None {
    note = get_note(note_id);
    if note is None {
        return None;
    }
    result: Insight | None = None;
    try {
        result = _insight_for(note.title, note.body);
    } except OutputConversionError {
        return None;
    }
    return result;
}

def find_notes(word: str) -> list[str] {
    w = word.lower();
    matches: list[str] = [];
    for n in [root -->][?:Note] {
        if w in n.title.lower() or w in n.body.lower() {
            matches.append(n.title);
        }
    }
    return sorted(matches, key=lambda (t: str) -> str { return t.lower(); });
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for.";

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
sem ask.question = "The question to answer.";
