import from jaclang.byllm.lib { Model }
import from models { Note }

glob llm = Model(model_name="gpt-4o-mini");

def:pub summarize_note(note: Note) -> str by llm();

sem summarize_note = "Summarize this note in 1-2 sentences.";
sem summarize_note.note = "The note to summarize.";

def:pub ask_about_notes(question: str, notes: list[Note]) -> str by llm();

sem ask_about_notes = "Answer questions about a collection of notes.";
sem ask_about_notes.question = "The user's question.";
sem ask_about_notes.notes = "The notes to search for answers.";
