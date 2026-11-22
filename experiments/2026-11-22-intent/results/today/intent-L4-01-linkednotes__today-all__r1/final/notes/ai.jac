import from jaclang.byllm.lib { Model }
import from notes.store { Note, find_owned_note }

glob note_llm: Model = Model(model_name="gpt-4o-mini");

def summarize_note_text(content: str) -> str by note_llm(temperature=0.3, max_tokens=300);
sem summarize_note_text = "Write a concise 2-4 sentence summary of a note's content, capturing its key points in plain language.";
sem summarize_note_text.content = "The full text content of the note to summarize.";

def answer_from_notes(question: str, notes_context: str) -> str by note_llm(temperature=0.2, max_tokens=600);
sem answer_from_notes = "Answer the user's question using ONLY information found in the provided notes. If the notes don't contain the answer, say so clearly instead of guessing.";
sem answer_from_notes.question = "The user's question about their personal notes.";
sem answer_from_notes.notes_context = "All of the user's notes concatenated together, each preceded by its title.";

def:protect summarize_note(note_id: str) -> str | None {
    note = find_owned_note(note_id);
    if note is None {
        return None;
    }
    if not note.content.strip() {
        return "This note is empty - add some content first and then summarize.";
    }
    return summarize_note_text(note.content);
}

def:protect ask_about_notes(question: str) -> str {
    notes = [root -->][?:Note];
    if not notes {
        return "You don't have any notes yet. Write a note first, then ask me about it.";
    }
    parts: list[str] = [];
    for n in notes {
        snippet = n.content[:2000];
        parts.append(f"Title: {n.title}\n{snippet}");
    }
    context = "\n\n---\n\n".join(parts);
    return answer_from_notes(question, context);
}
