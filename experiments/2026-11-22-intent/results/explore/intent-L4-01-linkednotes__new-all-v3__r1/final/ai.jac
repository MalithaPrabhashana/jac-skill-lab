import from jaclang.byllm.lib { Model }
import from store { find_note, list_notes }

glob llm = Model(model_name="gpt-4o-mini");

def summarize_text(title: str, content: str) -> str by llm();
sem summarize_text = "Summarize a personal note in 2-3 concise sentences, capturing its key points.";
sem summarize_text.title = "The note's title.";
sem summarize_text.content = "The note's full text content.";

def answer_question(notes_context: str, question: str) -> str by llm();
sem answer_question = "Answer the user's question using only the information found in the notes provided below. If the notes don't contain the answer, say you don't know based on the notes.";
sem answer_question.notes_context = "All of the user's notes, each with a title and content.";
sem answer_question.question = "The user's question about their notes.";

def:protect summarize_note(note_id: str) -> str {
    n = find_note(note_id);
    if n is None {
        return "Note not found.";
    }
    if not n.content.strip() {
        return "This note has no content to summarize yet.";
    }
    return summarize_text(n.title, n.content);
}

def:protect ask_about_notes(question: str) -> str {
    all_notes = list_notes();
    if len(all_notes) == 0 {
        return "You don't have any notes yet. Write some first, then ask me about them.";
    }
    context = "";
    for n in all_notes {
        context += "Title: " + n.title + "\nContent: " + n.content + "\n---\n";
    }
    return answer_question(context, question);
}
