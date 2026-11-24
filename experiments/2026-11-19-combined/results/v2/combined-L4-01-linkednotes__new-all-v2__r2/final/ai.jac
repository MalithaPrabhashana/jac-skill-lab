import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { get_note, list_notes }

glob insight_llm = MockLLM(outputs=[]);
glob ask_llm = MockLLM(outputs=[]);

obj Insight {
    has summary: str,
        tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

def summarize_note(title: str, body: str) -> Insight by insight_llm();
sem summarize_note = "Summarize one note and suggest tags.";
sem summarize_note.title = "The note's title.";
sem summarize_note.body = "The note's body.";

def find_notes(word: str) -> list[str] {
    needle = word.lower();
    matches: list[str] = [];
    for s in list_notes() {
        view = get_note(s.id);
        if view is not None and (needle in view.title.lower() or needle in view.body.lower()) {
            matches.append(view.title);
        }
    }
    return sorted(matches);
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for.";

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

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
sem ask.question = "The question.";
