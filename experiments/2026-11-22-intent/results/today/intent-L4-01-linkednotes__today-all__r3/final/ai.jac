"""LinkedNotes - AI features.

Summarizing a single note and answering free-form questions grounded in the
caller's own notes, both backed by gpt-4o-mini.
"""

import from jaclang.byllm.lib { Model }
import from notes_data { Note, find_owned_note }

glob notes_llm: Model = Model(model_name="gpt-4o-mini");

obj NoteSummary {
    has summary: str,
        key_points: list[str];
}
sem NoteSummary.summary = "A concise 2-3 sentence summary of the note's content.";
sem NoteSummary.key_points = "3 to 5 short bullet points capturing the key ideas in the note.";

def summarize_text(title: str, content: str) -> NoteSummary by notes_llm(temperature=0.2);
sem summarize_text = "Summarize a personal note given its title and full text content.";
sem summarize_text.title = "The note's title.";
sem summarize_text.content = "The note's full text content.";

def:protect summarize_note(note_id: str) -> NoteSummary | None {
    n = find_owned_note(note_id);
    if n is None {
        return None;
    }
    return summarize_text(n.title, n.content);
}

obj NotesAnswer {
    has answer: str,
        referenced_titles: list[str];
}
sem NotesAnswer.answer = "A direct answer to the user's question, grounded only in the provided notes.";
sem NotesAnswer.referenced_titles = "Titles of the notes actually used to answer. Empty if none were relevant.";

def answer_question(question: str, notes_context: str) -> NotesAnswer by notes_llm(temperature=0.2);
sem answer_question = "Answer the user's question using only the information inside notes_context, a collection of the user's personal notes. If the notes do not contain the answer, say so clearly instead of guessing.";
sem answer_question.question = "The user's question about their notes.";
sem answer_question.notes_context = "The user's notes, each introduced by a '### <title>' heading followed by its content.";

def build_notes_context(notes_list: list[Note]) -> str {
    parts: list[str] = [];
    for n in notes_list {
        body = n.content;
        if len(body) > 4000 {
            body = body[:4000] + "...";
        }
        parts.append(f"### {n.title}\n{body}");
    }
    return "\n\n".join(parts);
}

def:protect ask_notes(question: str) -> NotesAnswer {
    all_notes = [root -->][?:Note];
    if len(all_notes) == 0 {
        return NotesAnswer(answer="You don't have any notes yet.", referenced_titles=[]);
    }
    context = build_notes_context(all_notes);
    return answer_question(question, context);
}
