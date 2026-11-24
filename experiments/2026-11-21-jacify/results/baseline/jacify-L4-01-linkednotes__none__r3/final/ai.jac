"""The two model-backed features: a note's insight, and questions answered from the notes."""

import from jaclang.byllm.lib { MockLLM }
import from jaclang.byllm.exceptions { OutputConversionError }
import from store { _find_note, _owned_notes }


obj:pub Insight {
    has summary: str,
        tags: list[str] = [];
}

sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(
    outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"])] * 20
);
glob ask_llm = MockLLM(outputs=["A demo answer."] * 20);


"""Summarize one note and suggest tags."""
def:priv _summarize(title: str, body: str) -> Insight by insight_llm();

def:protect note_insight(note_id: str) -> Insight | None {
    note = _find_note(note_id);
    if note is None {
        return None;
    }
    try {
        return _summarize(note.title, note.body);
    } except OutputConversionError {
        return None;
    }
}

"""Find the titles of the user's notes whose title or body contains a word."""
def:pub find_notes(word: str) -> list[str] {
    w = word.lower();
    hits = [
        n.title for n in _owned_notes()
        if w in n.title.lower() or w in n.body.lower()
    ];
    return sorted(hits, key=str.lower);
}

"""Answer a question about the user's notes."""
def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
