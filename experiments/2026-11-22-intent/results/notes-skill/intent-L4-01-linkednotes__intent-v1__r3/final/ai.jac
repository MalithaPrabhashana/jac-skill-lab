import from jaclang.byllm.lib { Model }
import from store { Note, get_note, list_notes }

glob llm = Model(model_name="gpt-4o-mini");

def summarize_text(title: str, content: str) -> str by llm();
sem summarize_text = "Write a concise 2-3 sentence summary of this personal note for its author.";
sem summarize_text.title = "The note's title.";
sem summarize_text.content = "The note's full text content.";

def answer_question(question: str, notes_context: str) -> str by llm();
sem answer_question = "Answer the user's question using only the information found in their notes below. If the notes do not contain the answer, say you could not find it in their notes.";
sem answer_question.question = "The user's question.";
sem answer_question.notes_context = "All of the user's notes, each with a title and content, separated by lines of dashes.";

def:protect summarize_note(note_id: str) -> str | None {
    n: Note | None = get_note(note_id);
    if n is None {
        return None;
    }
    if not n.content.strip() {
        return "This note has no content yet.";
    }
    return summarize_text(n.title, n.content);
}

def:protect ask_notes(question: str) -> str | None {
    q: str = question.strip();
    if not q {
        return None;
    }
    notes: list[Note] = list_notes();
    if len(notes) == 0 {
        return "You don't have any notes yet.";
    }
    parts: list[str] = [];
    for n in notes {
        parts.append("Title: " + n.title + "\n" + n.content);
    }
    context: str = "\n---\n".join(parts);
    return answer_question(q, context);
}
