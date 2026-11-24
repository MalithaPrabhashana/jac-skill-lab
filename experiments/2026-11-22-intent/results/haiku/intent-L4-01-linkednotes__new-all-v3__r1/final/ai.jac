import os;
import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

def:pub summarize_note(title: str, content: str) -> str by llm();
sem summarize_note = "Summarize the note in 2-3 sentences focusing on main ideas.";
sem summarize_note.title = "The note title.";
sem summarize_note.content = "The note content.";

def:pub answer_question(notes_context: str, question: str) -> str by llm();
sem answer_question = "Answer the question based on the provided notes context.";
sem answer_question.notes_context = "Concatenated content of all relevant notes.";
sem answer_question.question = "The user's question.";
