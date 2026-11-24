import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note, get_note }

obj Insight {
    has summary: str,
        tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(outputs=[]);
glob ask_llm = MockLLM(outputs=[]);

def _summarize(title: str, body: str) -> Insight by insight_llm();
sem _summarize = "Summarize one note and suggest tags.";
sem _summarize.title = "The note's title.";
sem _summarize.body = "The note's body.";

def:protect note_insight(note_id: str) -> Insight | None {
    note = get_note(note_id);
    if note is None {
        return None;
    }
    try {
        return _summarize(note.title, note.body);
    } except OutputConversionError {
        return None;
    }
}

def find_notes(word: str) -> list[str] {
    w = word.lower();
    result: list[str] = [];
    for n in [root -->][?:Note] {
        if w in n.title.lower() or w in n.body.lower() {
            result.append(n.title);
        }
    }
    return sorted(result, key=lambda (s: str) -> str { return s.lower(); });
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";
sem find_notes.word = "The word to search for.";

def:protect ask(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask = "Answer a question about the user's notes.";
sem ask.question = "The question to answer.";
