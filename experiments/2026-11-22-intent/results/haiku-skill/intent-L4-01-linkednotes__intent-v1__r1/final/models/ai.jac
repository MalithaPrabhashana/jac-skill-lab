import jaclang.byllm.lib;

glob llm = jaclang.byllm.lib.Model(model_name="gpt-4o-mini");

def:pub summarize_note(title: str, content: str) -> str by llm();
sem summarize_note = "Summarize the note in 2-3 sentences.";
sem summarize_note.title = "The title of the note.";
sem summarize_note.content = "The full content of the note.";

def:pub answer_question(question: str, notes_text: str) -> str by llm();
sem answer_question = "Answer the question based on the provided notes.";
sem answer_question.question = "The question to answer.";
sem answer_question.notes_text = "The concatenated content of relevant notes.";
