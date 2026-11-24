"""Linked notes - model-backed insight and question answering."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, get_note }

obj Insight {
    has summary: str;
    has tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm: MockLLM = MockLLM(
    outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for _ in range(20)]
);

glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def summarize_note(title: str, body: str) -> Insight by insight_llm();
sem summarize_note = "Summarize one note and suggest tags.";
sem summarize_note.title = "The note's title.";
sem summarize_note.body = "The note's body text.";

def:protect note_insight(note_id: str) -> Insight | None {
    note_view = get_note(note_id);
    if note_view is None {
        return None;
    }
    try {
        return summarize_note(note_view.title, note_view.body);
    } except OutputConversionError {
        return None;
    }
}

def find_notes(word: str) -> list[str] {
    lower_word = word.lower();
    titles: list[str] = [];
    for n in [root -->][?:Note] {
        if lower_word in n.title.lower() or lower_word in n.body.lower() {
            titles.append(n.title);
        }
    }
    titles.sort(key=lambda (t: str) { t.lower(); });
    return titles;
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for in a note's title or body.";

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
sem ask.question = "The question to answer.";
