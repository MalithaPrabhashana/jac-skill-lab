import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Note }

def:priv find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

obj Insight {
    has summary: str,
        tags: list[str];
}
sem Insight.tags = "Up to three lowercase tags.";

glob insight_llm = MockLLM(outputs=[Insight(summary="A demo summary.", tags=["demo", "notes"]) for i in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for i in range(20)]);

def:priv note_insight_model(title: str, body: str) -> Insight by insight_llm();
sem note_insight_model = "Summarize one note and suggest tags.";
sem note_insight_model.title = "The note's title.";
sem note_insight_model.body = "The note's body.";

def find_notes(word: str) -> list[str] {
    lower_word = word.lower();
    titles: list[str] = [];
    for n in [root -->][?:Note] {
        if lower_word in n.title.lower() or lower_word in n.body.lower() {
            titles.append(n.title);
        }
    }
    return sorted(titles, key=lambda (t: str) { t.lower(); });
}
sem find_notes = "Find the titles of the user's notes whose title or body contains a word.";

def:priv ask_model(question: str) -> str by ask_llm(tools=[find_notes]);
sem ask_model = "Answer a question about the user's notes.";

def:protect note_insight(note_id: str) -> Insight | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    try {
        return note_insight_model(n.title, n.body);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return ask_model(question);
}
