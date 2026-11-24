"""The two model-backed features: a note's insight, and questions answered from the notes."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, find_note }

obj Insight {
    has summary: str;
    has tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(
    outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for _ in range(20)]
);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def summarize(title: str, body: str) -> Insight by insight_llm();
sem summarize = "Summarize one note and suggest tags.";
sem summarize.title = "The note's title.";
sem summarize.body = "The note's body.";

def:pub find_notes(word: str) -> list[str] {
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

def:protect note_insight(note_id: str) -> Insight | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    try {
        return summarize(n.title, n.body);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
sem ask.question = "The question to ask.";
