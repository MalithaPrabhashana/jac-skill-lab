import from jaclang.byllm.lib { Model }
import from store { Note, get_note, ListNotes }

glob llm = Model(model_name="gpt-4o-mini");

def summarize(title: str, content: str) -> str by llm();
sem summarize = "Summarize the note in 2-3 concise sentences for someone who wants the gist fast.";
sem summarize.title = "The note's title.";
sem summarize.content = "The note's full body text.";

def answer_question(question: str, notes_context: str) -> str by llm();
sem answer_question = "Answer the question using only the information inside notes_context, which contains the user's personal notes. If the notes do not contain the answer, say so plainly instead of guessing.";
sem answer_question.question = "The user's question about their own notes.";
sem answer_question.notes_context = "All of the user's notes, each as a title and body.";

def:protect summarize_note(note_id: str) -> str | None {
    n = get_note(note_id);
    if n is None {
        return None;
    }
    return summarize(n.title, n.content);
}

def:protect ask_about_notes(question: str) -> str {
    if not question.strip() {
        return "Ask a question first.";
    }
    all_notes = (root spawn ListNotes()).reports;
    if len(all_notes) == 0 {
        return "You don't have any notes yet.";
    }
    parts: list[str] = [];
    for n in all_notes {
        parts.append(f"Title: {n.title}\nContent: {n.content}");
    }
    context = "\n\n".join(parts);
    return answer_question(question.strip(), context);
}
