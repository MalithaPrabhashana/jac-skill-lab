"""The two model-backed features: a note's insight, and questions answered from the notes."""

import from jaclang.byllm.lib { MockLLM }
import from jaclang.byllm.exceptions { OutputConversionError }
import from store { list_notes, get_note }

obj Insight {
    has summary: str,
        tags: list[str];
}

sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm: MockLLM = MockLLM(
         outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for _ in range(20)]
     ),
     ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for _ in range(20)]);

"""Summarize one note and suggest tags."""
def _summarize_note(title: str, body: str) -> Insight by insight_llm();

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

"""Find the titles of the user's notes whose title or body contains a word."""
def:pub find_notes(word: str) -> list[str] {
    w = word.lower();
    titles: list[str] = [];
    for summary in list_notes() {
        full = get_note(summary.id);
        if full is not None and (w in full.title.lower() or w in full.body.lower()) {
            titles.append(full.title);
        }
    }
    return sorted(titles, key=str.lower);
}

"""Answer a question about the user's notes."""
def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
