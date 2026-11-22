import from jaclang.byllm.lib { Model }
import from server.notes { Note, get_note, list_notes }

glob llm = Model(model_name="gpt-4o-mini");

def summarize(title: str, text: str) -> str by llm();
sem summarize = "Summarize a personal note in 2-3 concise sentences, capturing the key points.";
sem summarize.title = "The note's title.";
sem summarize.text = "The note's full content.";

def answer_question(notes_context: str, question: str) -> str by llm();
sem answer_question = "Answer the user's question using only the information found in their notes, provided below. If the notes don't contain the answer, say so plainly.";
sem answer_question.notes_context = "The user's notes, each separated by a blank line, with a title and body.";
sem answer_question.question = "The question to answer.";

def:protect summarize_note(note_id: str) -> str {
    n = get_note(note_id);
    if n is None {
        return "";
    }
    if not n.text.strip() {
        return "This note is empty.";
    }
    return summarize(n.title, n.text);
}

def:protect ask_notes(question: str) -> str {
    if not question.strip() {
        return "";
    }
    notes = list_notes();
    if not notes {
        return "You don't have any notes yet.";
    }
    parts: list[str] = [];
    for n in notes {
        parts.append("Title: " + n.title + "\n" + n.text);
    }
    context = "\n\n".join(parts);
    return answer_question(context, question);
}
