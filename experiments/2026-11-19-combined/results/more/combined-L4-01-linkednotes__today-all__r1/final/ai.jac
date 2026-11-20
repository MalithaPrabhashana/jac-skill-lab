"""Linked notes - model-backed insight and question answering."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, get_note }

obj Insight {
    has summary: str,
        tags: list[str];
}
sem Insight.summary = "A one or two sentence summary of the note.";
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm: MockLLM = MockLLM(
    outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for _ in range(20)]
);

glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def find_notes(word: str) -> list[str] {
    needle = word.lower();
    titles: list[str] = [];
    for n in [root -->][?:Note] {
        if needle in n.title.lower() or needle in n.body.lower() {
            titles.append(n.title);
        }
    }
    return sorted(titles, key=lambda (t: str) { t.lower(); });
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for.";

def _summarize_note(title: str, body: str) -> Insight by insight_llm();
sem _summarize_note = "Summarize one note and suggest tags.";
sem _summarize_note.title = "The note's title.";
sem _summarize_note.body = "The note's body.";

def _answer_question(question: str) -> str by ask_llm(tools=[find_notes]);
sem _answer_question = "Answer a question about the user's notes.";
sem _answer_question.question = "The question to answer.";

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

def:protect ask(question: str) -> str {
    return _answer_question(question);
}
