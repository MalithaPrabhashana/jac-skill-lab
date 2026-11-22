import from store { Note, _find_mine }

def summarize_text(text: str) -> str by llm();
sem summarize_text = "Write a clear, concise 2-3 sentence summary of a note's content, capturing its key points.";
sem summarize_text.text = "The full text content of the note to summarize.";

def answer_question(question: str, context: str) -> str by llm();
sem answer_question = "Answer the user's question using only the information found in the notes context below. If the answer cannot be found in the notes, say so clearly instead of guessing.";
sem answer_question.question = "The question the user is asking about their own notes.";
sem answer_question.context = "The user's notes (title and content for each), separated by '---'. This is the only source of truth available.";

def:protect summarize_note(note_id: str) -> str {
    n = _find_mine(note_id);
    if n is None {
        return "Note not found.";
    }
    if len(n.content.strip()) == 0 {
        return "This note has no content yet.";
    }
    return summarize_text(n.content);
}

def:protect ask_about_notes(question: str) -> str {
    my_notes = [root --> [?:Note]];
    if len(my_notes) == 0 {
        return "You don't have any notes yet.";
    }
    parts: list[str] = [];
    for n in my_notes {
        parts.append(f"Title: {n.title}\n{n.content}");
    }
    context = "\n---\n".join(parts);
    return answer_question(question, context);
}
