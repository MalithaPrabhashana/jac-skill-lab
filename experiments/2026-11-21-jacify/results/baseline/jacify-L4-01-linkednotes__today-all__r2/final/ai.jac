"""The two model-backed features: a note's insight, and questions answered from the notes."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, _find_note }

obj Insight {
    has summary: str;
    has tags: list[str];
}
sem Insight.summary = "A short summary of the note.";
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"])] * 20);
glob ask_llm = MockLLM(outputs=["A demo answer."] * 20);

def summarize_note(title: str, body: str) -> Insight by insight_llm();
sem summarize_note = "Summarize one note and suggest tags.";
sem summarize_note.title = "The note's title.";
sem summarize_note.body = "The note's body text.";

def:pub find_notes(word: str) -> list[str] {
    w = word.lower();
    notes = [root --> ][?:Note];
    hits = [n.title for n in notes if w in n.title.lower() or w in n.body.lower()];
    return sorted(hits, key=lambda (t: str) { t.lower(); });
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for.";

def answer_question(question: str) -> str by ask_llm(tools=[find_notes], max_react_iterations=5);
sem answer_question = "Answer a question about the user's notes.";
sem answer_question.question = "The question to answer.";

def:protect note_insight(note_id: str) -> Insight | None {
    n = _find_note(note_id);
    if n is None {
        return None;
    }
    try {
        return summarize_note(n.title, n.body);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return answer_question(question);
}
