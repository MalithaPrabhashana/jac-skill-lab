"""The two model-backed features: a note's insight, and questions answered from the notes."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { get_note, list_notes }

obj Insight {
    has summary: str = "",
        tags: list[str] = [];
}

sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(
    outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for _ in range(50)]
);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(50)]);

def summarize(title: str, body: str) -> Insight by insight_llm();

sem summarize = "Summarize one note and suggest tags.";

def find_notes(word: str) -> list[str] {
    w = word.lower();
    found: list[str] = [];
    for s in list_notes() {
        v = get_note(s.id);
        if v is not None and (w in v.title.lower() or w in v.body.lower()) {
            found.append(v.title);
        }
    }
    return sorted(found);
}

sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";

def answer(question: str) -> str by ask_llm(tools=[find_notes]);

sem answer = "Answer a question about the user's notes.";

def:protect note_insight(note_id: str) -> Insight | None {
    v = get_note(note_id);
    if v is None {
        return None;
    }
    try {
        return summarize(v.title, v.body);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return answer(question);
}
