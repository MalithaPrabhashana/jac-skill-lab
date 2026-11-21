"""The two model-backed features: a note's insight, and questions answered
from the notes. Demo mode uses MockLLMs so the app works with no real model
and no network; replace `insight_llm` / `ask_llm` to use a real model."""

import from jaclang.byllm.lib { MockLLM }
import from jaclang.byllm.exceptions { OutputConversionError }
import from store { Note }

obj:pub Insight {
    has summary: str,
        tags: list[str];
}

sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(
    outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"])] * 20
);
glob ask_llm = MockLLM(outputs=["A demo answer."] * 20);

def _find(note_id: str) -> Note | None {
    for n in [root --> [?:Note]] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

"""Summarize one note and suggest tags."""
def _summarize(title: str, body: str) -> Insight by insight_llm();

def:protect note_insight(note_id: str) -> Insight | None {
    n = _find(note_id);
    if n is None {
        return None;
    }
    try {
        return _summarize(n.title, n.body);
    } except OutputConversionError {
        return None;
    }
}

"""Find the titles of the user's notes whose title or body contains a word."""
def:pub find_notes(word: str) -> list[str] {
    w = word.lower();
    return sorted(
        [
            n.title
            for n in [root --> [?:Note]]
            if w in n.title.lower() or w in n.body.lower()
        ]
    );
}

"""Answer a question about the user's notes."""
def _answer(question: str) -> str by ask_llm(tools=[find_notes]);

def:protect ask(question: str) -> str {
    return _answer(question);
}
