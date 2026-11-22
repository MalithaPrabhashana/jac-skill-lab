import from graph { Note, Links, RelatedNotes }
import from jaclang.byllm.lib { MockLLM }

obj SummarizeResult {
    has summary: str;
}

obj QAResult {
    has answer: str;
}

glob llm = MockLLM(outputs=[
    SummarizeResult(summary="This is a placeholder summary. The AI summarized the note content.") for _ in range(100)
]);

def:protect create_note(title: str, content: str) -> Note | None {
    if not title.strip() or not content.strip() { return None; }
    return root ++> Note(title=title.strip(), content=content.strip());
}

def:protect list_notes -> list[Note] {
    return [root -->][?:Note];
}

def:protect get_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect update_note(note_id: str, title: str, content: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            n.title = title.strip();
            n.content = content.strip();
            return True;
        }
    }
    return False;
}

def:protect delete_note(note_id: str) -> bool {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            del n;
            return True;
        }
    }
    return False;
}

def:protect link_notes(from_id: str, to_id: str, description: str = "") -> bool {
    from_note: Note | None = None;
    to_note: Note | None = None;

    for n in [root -->][?:Note] {
        if jid(n) == from_id { from_note = n; }
        if jid(n) == to_id { to_note = n; }
    }

    if from_note is None or to_note is None { return False; }

    for n in [from_note -->][?:Note] {
        if jid(n) == jid(to_note) { return False; }
    }

    from_note +>:Links(description=description):+> to_note;
    return True;
}


def:protect get_related_notes(note_id: str) -> list[Note] {
    result: list[Note] = [];
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            w = RelatedNotes();
            n spawn w;
            result = w.seen;
            break;
        }
    }
    return result;
}

def:protect summarize_note(content: str) -> SummarizeResult by llm();

sem summarize_note = "Summarize the note content in 1-2 sentences.";
sem summarize_note.content = "The note content to summarize.";

def:protect answer_question(question: str, notes_text: str) -> QAResult by llm();

sem answer_question = "Answer the question based on the provided notes.";
sem answer_question.question = "The user's question.";
sem answer_question.notes_text = "The notes content to answer from.";
