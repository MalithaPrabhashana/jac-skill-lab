import from jaclang.byllm.lib { Model }

node Note {
    has title: str,
        content: str;
}

edge LinksTo: Note --> Note {}

obj RelatedNote {
    has id: str,
        title: str,
        hops: int;
}

obj NoteContext {
    has title: str,
        content: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def summarize_text(content: str) -> str by llm();
sem summarize_text = "Summarize a personal note in 2-3 short, clear sentences, capturing its key points.";
sem summarize_text.content = "The full text content of the note.";

def answer_question(question: str, notes: list[NoteContext]) -> str by llm();
sem answer_question = "Answer the user's question using only the information found in their notes below. If the notes do not contain the answer, say so plainly instead of guessing.";
sem answer_question.question = "The user's question about their own notes.";
sem answer_question.notes = "All of the user's notes, each with a title and its full content.";

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect create_note(title: str, content: str) -> Note | None {
    t = title.strip();
    if not t {
        return None;
    }
    return root ++> Note(title=t, content=content.strip());
}

def:protect list_notes -> list[Note] {
    return [root -->][?:Note];
}

def:protect get_note(note_id: str) -> Note | None {
    return find_note(note_id);
}

def:protect update_note(note_id: str, title: str, content: str) -> bool {
    t = title.strip();
    if not t {
        return False;
    }
    n = find_note(note_id);
    if n is None {
        return False;
    }
    n.title = t;
    n.content = content.strip();
    return True;
}

def:protect delete_note(note_id: str) -> bool {
    n = find_note(note_id);
    if n is None {
        return False;
    }
    del [edge n ->:LinksTo:->];
    del [edge n <-:LinksTo:<-];
    del n;
    return True;
}

def:protect link_notes(note_id: str, other_id: str) -> bool {
    if note_id == other_id {
        return False;
    }
    a = find_note(note_id);
    b = find_note(other_id);
    if a is None or b is None {
        return False;
    }
    if len([edge a ->:LinksTo:-> b]) > 0 {
        return True;
    }
    a +>:LinksTo:+> b;
    b +>:LinksTo:+> a;
    return True;
}

def:protect unlink_notes(note_id: str, other_id: str) -> bool {
    a = find_note(note_id);
    b = find_note(other_id);
    if a is None or b is None {
        return False;
    }
    del [edge a ->:LinksTo:-> b];
    del [edge b ->:LinksTo:-> a];
    return True;
}

def:protect get_linked_notes(note_id: str) -> list[Note] {
    n = find_note(note_id);
    if n is None {
        return [];
    }
    return [n ->:LinksTo:->];
}

def:protect get_related_notes(note_id: str) -> list[RelatedNote] {
    start = find_note(note_id);
    if start is None {
        return [];
    }
    visited: list[Note] = [start];
    frontier: list[Note] = [start];
    result: list[RelatedNote] = [];
    hops = 0;
    while len(frontier) > 0 and hops < 10 {
        next_frontier: list[Note] = [];
        for cur in frontier {
            for nb in [cur ->:LinksTo:->] {
                if nb not in visited {
                    visited.append(nb);
                    next_frontier.append(nb);
                    result.append(RelatedNote(id=jid(nb), title=nb.title, hops=hops + 1));
                }
            }
        }
        frontier = next_frontier;
        hops += 1;
    }
    return result;
}

def:protect summarize_note_api(note_id: str) -> str | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    if not n.content.strip() {
        return "This note has no content to summarize yet.";
    }
    try {
        return summarize_text(n.content);
    } except Exception as e {
        return "Sorry, the summary could not be generated right now.";
    }
}

def:protect ask_about_notes(question: str) -> str {
    q = question.strip();
    if not q {
        return "Please ask a question.";
    }
    notes = [root -->][?:Note];
    if len(notes) == 0 {
        return "You don't have any notes yet.";
    }
    ctxs = [NoteContext(title=n.title, content=n.content) for n in notes];
    try {
        return answer_question(q, ctxs);
    } except Exception as e {
        return "Sorry, I couldn't get an answer right now.";
    }
}
