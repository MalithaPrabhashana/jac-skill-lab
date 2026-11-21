"""The two model-backed features: a note's insight, and questions answered from the notes."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, note_by_id }

obj Insight {
    has summary: str,
        tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def _summarize(title: str, body: str) -> Insight by insight_llm();
sem _summarize = "Summarize one note and suggest tags.";

def:pub find_notes(word: str) -> list[str] {
    w = word.lower();
    titles: list[str] = [];
    for n in [root -->][?:Note] {
        if w in n.title.lower() or w in n.body.lower() {
            titles.append(n.title);
        }
    }
    return sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";

def:protect note_insight(note_id: str) -> Insight | None {
    row = note_by_id(note_id);
    if row is None {
        return None;
    }
    try {
        return _summarize(row.title, row.body);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
