import from jaclang.byllm.lib { Model }

obj SummaryResult {
    has summary: str;
    has key_points: list[str];
}

obj AnswerResult {
    has answer: str;
    has confidence: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def:protect summarize_note(title: str, content: str) -> SummaryResult by llm();

sem summarize_note = "Summarize the note in 1-2 sentences and extract 3 key points as a list.";
sem summarize_note.title = "The title of the note.";
sem summarize_note.content = "The full content of the note to summarize.";

def:protect answer_about_note(title: str, content: str, question: str) -> AnswerResult by llm();

sem answer_about_note = "Answer the question about the note. Rate confidence as high/medium/low.";
sem answer_about_note.title = "The title of the note.";
sem answer_about_note.content = "The full content of the note.";
sem answer_about_note.question = "The question to answer about the note.";
