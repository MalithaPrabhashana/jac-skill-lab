# The two model-backed features: a note's insight, and questions answered from the notes.

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { NoteNode, get_note }

obj Insight {
    has summary: str;
    has tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(
    outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"])] * 20
);
glob ask_llm = MockLLM(outputs=["A demo answer."] * 20);

def _summarize(title: str, body: str) -> Insight by insight_llm();
sem _summarize = "Summarize one note and suggest tags.";
sem _summarize.title = "The note's title.";
sem _summarize.body = "The note's body text.";

def:protect note_insight(note_id: str) -> Insight | None {
    view = get_note(note_id);
    if view is None {
        return None;
    }
    try {
        return _summarize(view.title, view.body);
    } except OutputConversionError {
        return None;
    }
}

def:pub find_notes(word: str) -> list[str] {
    w = word.lower();
    notes = [root -->][?:NoteNode];
    hits = [n.title for n in notes if w in n.title.lower() or w in n.body.lower()];
    return sorted(hits, key=lambda (t: str) { t.lower(); });
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for.";

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
sem ask.question = "The question to answer.";
