import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, find_note }

obj Insight {
    has summary: str;
    has tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm: MockLLM = MockLLM(outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for _ in range(20)]);
glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def summarize_note(title: str, body: str) -> Insight by insight_llm();
sem summarize_note = "Summarize one note and suggest tags.";
sem summarize_note.title = "The note's title.";
sem summarize_note.body = "The note's body.";

def:priv find_notes(word: str) -> list[str] {
    w = word.lower();
    titles: list[str] = [];
    for n in [root -->][?:Note] {
        if w in n.title.lower() or w in n.body.lower() {
            titles.append(n.title);
        }
    }
    titles.sort(key=lambda (t: str) { t.lower(); });
    return titles;
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for.";

def answer_question(question: str) -> str by ask_llm(tools=[find_notes]);
sem answer_question = "Answer a question about the user's notes.";
sem answer_question.question = "The question being asked.";

def:protect note_insight(note_id: str) -> Insight | None {
    target = find_note(note_id);
    if target is None {
        return None;
    }
    try {
        return summarize_note(target.title, target.body);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return answer_question(question);
}
