import from jaclang.byllm.lib { Model, ByLLMError }
import from notes { find_note, Note }

glob llm: Model = Model(model_name="gpt-4o-mini");

def summarize_text(title: str, content: str) -> str by llm();
sem summarize_text = "Write a clear, concise 2-4 sentence summary of a personal note, highlighting its key points and any action items.";
sem summarize_text.title = "The note's title.";
sem summarize_text.content = "The note's full text content.";

def answer_question(context: str, question: str) -> str by llm();
sem answer_question = "Answer the question using ONLY information found in the notes given as context. If the answer cannot be found there, say you don't know based on the notes. Be concise, and reference note titles when it helps.";
sem answer_question.context = "The user's notes, each shown as a title followed by its content, separated by a divider.";
sem answer_question.question = "The question to answer about the notes.";

def:protect summarize_note(note_id: str) -> str {
    note = find_note(note_id);
    if note is None {
        return "Note not found.";
    }
    if not note.content.strip() {
        return "This note is empty - add some content first.";
    }
    try {
        return summarize_text(note.title, note.content);
    } except ByLLMError {
        return "Sorry, the AI summary isn't available right now.";
    }
}

def:protect ask_about_notes(question: str) -> str {
    my_notes = [root -->][?:Note];
    if not my_notes {
        return "You don't have any notes yet - write one first.";
    }
    parts: list[str] = [];
    for n in my_notes {
        parts.append(f"Title: {n.title}\n{n.content}");
    }
    context = "\n\n---\n\n".join(parts);
    if len(context) > 12000 {
        context = context[:12000];
    }
    try {
        return answer_question(context, question);
    } except ByLLMError {
        return "Sorry, the AI assistant isn't available right now.";
    }
}
