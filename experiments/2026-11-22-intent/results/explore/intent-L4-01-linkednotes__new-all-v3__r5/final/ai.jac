import from jaclang.byllm.lib { Model }
import from store { Note, get_note, list_notes }

glob llm = Model(model_name="gpt-4o-mini");

def _summarize(title: str, text: str) -> str by llm();
sem _summarize = "Write a clear, concise 2-4 sentence summary of this note, capturing its key points.";
sem _summarize.title = "The note's title.";
sem _summarize.text = "The note's body text.";

def _ask(question: str, context: str) -> str by llm();
sem _ask = "Answer the user's question using only information found in the notes below. Be concise and direct. If the notes don't contain the answer, say you don't know based on the notes.";
sem _ask.question = "The user's question about their notes.";
sem _ask.context = "The user's notes. Each note starts with 'Title:' followed by its text, with notes separated by '---'.";

def _build_context(notes: list[Note]) -> str {
    parts: list[str] = [];
    for n in notes {
        parts.append("Title: " + n.title + "\n" + n.text);
    }
    return "\n\n---\n\n".join(parts);
}

def:protect summarize_note(note_id: str) -> str {
    n = get_note(note_id);
    if n is None { return ""; }
    if not n.text.strip() { return "This note has no content to summarize yet."; }
    return _summarize(n.title, n.text);
}

def:protect ask_about_notes(question: str) -> str {
    q = question.strip();
    if not q { return ""; }
    notes = list_notes();
    if len(notes) == 0 { return "You don't have any notes yet. Write some notes first."; }
    context = _build_context(notes);
    return _ask(q, context);
}
