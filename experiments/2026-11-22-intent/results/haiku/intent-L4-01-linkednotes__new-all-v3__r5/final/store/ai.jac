import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

def:protect summarize_note(text: str) -> str by llm();
sem summarize_note = "Summarize the note concisely in 1-2 sentences.";
sem summarize_note.text = "The full text of the note to summarize.";

def:protect answer_about_notes(question: str, context: str) -> str by llm();
sem answer_about_notes = "Answer the user's question based on the provided note context.";
sem answer_about_notes.question = "The question the user is asking.";
sem answer_about_notes.context = "The text of related notes that provide context.";
