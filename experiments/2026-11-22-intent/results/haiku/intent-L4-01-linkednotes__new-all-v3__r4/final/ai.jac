import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

def:pub summarize_note(note_id: str) -> str by llm();
sem summarize_note = "Create a one-sentence summary of the given note content.";

def:pub answer_question(user_id: str, question: str) -> str by llm();
sem answer_question = "Answer the question based on the user's notes.";
