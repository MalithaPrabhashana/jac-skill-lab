import from jaclang.byllm.lib { Model }
import from store { Note, find_note }

glob llm = Model(model_name="gpt-4o-mini");

def summarize_text(text: str) -> str by llm();
sem summarize_text = "Summarize a personal note in 2-3 concise sentences, capturing its key points.";
sem summarize_text.text = "The full title and body of the note to summarize.";

def answer_from_notes(question: str, notes_context: str) -> str by llm();
sem answer_from_notes = "Answer the user's question using only the information in the notes given below. If the notes do not contain the answer, say you don't know based on their notes.";
sem answer_from_notes.question = "The user's question.";
sem answer_from_notes.notes_context = "All of the user's notes, each shown as a title followed by its body.";

def:protect summarize_note(note_id: str) -> str {
    n = find_note(note_id);
    if n is None {
        return "Note not found.";
    }
    return summarize_text(n.title + "\n\n" + n.body);
}

def:protect ask_about_notes(question: str) -> str {
    q = question.strip();
    if not q {
        return "";
    }
    notes = [root -->][?:Note];
    if len(notes) == 0 {
        return "You don't have any notes yet.";
    }
    parts: list[str] = [];
    for n in notes {
        parts.append(n.title + ":\n" + n.body);
    }
    context = "\n\n".join(parts);
    return answer_from_notes(q, context);
}
