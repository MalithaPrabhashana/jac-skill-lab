import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

def:protect summarize_note(content: str) -> str by llm();
sem summarize_note = "Summarize the note content in 2-3 sentences.";
sem summarize_note.content = "The note text to summarize.";

def:protect answer_question(note_content: str, related_content: str, question: str) -> str by llm();
sem answer_question = "Answer a question based on a note and related notes.";
sem answer_question.note_content = "The main note content.";
sem answer_question.related_content = "Related note content for additional context.";
sem answer_question.question = "The user's question.";
