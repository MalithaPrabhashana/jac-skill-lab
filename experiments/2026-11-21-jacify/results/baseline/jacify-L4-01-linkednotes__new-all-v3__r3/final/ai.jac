"""The two model-backed features: a note's insight, and questions answered from the notes."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, _find_note }

obj Insight {
    has summary: str,
        tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def summarize_note(title: str, body: str) -> Insight by insight_llm();
sem summarize_note = "Summarize one note and suggest tags.";

def:protect note_insight(note_id: str) -> Insight | None {
    note = _find_note(note_id);
    if note is None {
        return None;
    }
    try {
        return summarize_note(note.title, note.body);
    } except OutputConversionError {
        return None;
    }
}

def:pub find_notes(word: str) -> list[str] {
    w = word.lower();
    return sorted([n.title for n in [root -->][?:Note] if w in n.title.lower() or w in n.body.lower()]);
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";

def answer_question(question: str) -> str by ask_llm(tools=[find_notes]);
sem answer_question = "Answer a question about the user's notes.";

def:protect ask(question: str) -> str {
    return answer_question(question);
}
