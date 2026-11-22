import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

node Note {
    has title: str,
        content: str = "";
}

edge Link: Note --> Note {}

obj RelatedNote {
    has id: str,
        title: str,
        depth: int;
}

def:protect create_note(title: str, content: str) -> Note | None {
    if not title.strip() {
        return None;
    }
    return root ++> Note(title=title.strip(), content=content);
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
    if not title.strip() {
        return False;
    }
    note = get_note(note_id);
    if note is None {
        return False;
    }
    note.title = title.strip();
    note.content = content;
    return True;
}

def:protect delete_note(note_id: str) -> bool {
    note = get_note(note_id);
    if note is None {
        return False;
    }

    neighbors: list[Note] = [note ->:Link:->];
    for nb in neighbors {
        nb_neighbors: list[Note] = [nb ->:Link:->];
        for e in [edge nb ->:Link:->] {
            del e;
        }
        for n in nb_neighbors {
            if jid(n) != jid(note) {
                nb +>:Link():+> n;
            }
        }
    }

    for e in [edge note ->:Link:->] {
        del e;
    }
    del note;
    return True;
}

def:protect link_notes(note_id: str, other_id: str) -> bool {
    if note_id == other_id {
        return False;
    }
    note_a = get_note(note_id);
    note_b = get_note(other_id);
    if note_a is None or note_b is None {
        return False;
    }

    for n in [note_a ->:Link:->] {
        if jid(n) == other_id {
            return False;
        }
    }

    note_a +>:Link():+> note_b;
    note_b +>:Link():+> note_a;
    return True;
}

def:protect unlink_notes(note_id: str, other_id: str) -> bool {
    if note_id == other_id {
        return False;
    }
    note_a = get_note(note_id);
    note_b = get_note(other_id);
    if note_a is None or note_b is None {
        return False;
    }

    neighbors_a: list[Note] = [note_a ->:Link:->];
    for e in [edge note_a ->:Link:->] {
        del e;
    }
    for n in neighbors_a {
        if jid(n) != jid(note_b) {
            note_a +>:Link():+> n;
        }
    }

    neighbors_b: list[Note] = [note_b ->:Link:->];
    for e in [edge note_b ->:Link:->] {
        del e;
    }
    for n in neighbors_b {
        if jid(n) != jid(note_a) {
            note_b +>:Link():+> n;
        }
    }
    return True;
}

def:protect get_related_notes(note_id: str) -> list[RelatedNote] {
    note = get_note(note_id);
    if note is None {
        return [];
    }

    visited: list[str] = [jid(note)];
    result: list[RelatedNote] = [];
    frontier: list[Note] = [note];
    depth = 0;

    while len(frontier) > 0 {
        depth += 1;
        next_frontier: list[Note] = [];
        for n in frontier {
            for nb in [n ->:Link:->] {
                nb_id = jid(nb);
                if nb_id not in visited {
                    visited.append(nb_id);
                    next_frontier.append(nb);
                    result.append(RelatedNote(id=nb_id, title=nb.title, depth=depth));
                }
            }
        }
        frontier = next_frontier;
    }
    return result;
}

def summarize_text(title: str, content: str) -> str by llm();
sem summarize_text = "Write a concise 2-3 sentence summary of this note for the user who wrote it.";
sem summarize_text.title = "The note's title.";
sem summarize_text.content = "The note's full text content.";

def:protect summarize_note(note_id: str) -> str {
    note = get_note(note_id);
    if note is None {
        return "";
    }
    return summarize_text(note.title, note.content);
}

def answer_question(question: str, notes_context: str) -> str by llm();
sem answer_question = "Answer the user's question using only the information found in their notes below. If the notes don't contain the answer, say so clearly.";
sem answer_question.question = "The user's question.";
sem answer_question.notes_context = "The user's notes, each listed with its title and content.";

def:protect ask_about_notes(question: str) -> str {
    notes = list_notes();
    if len(notes) == 0 {
        return "You don't have any notes yet.";
    }
    context = "";
    for n in notes {
        context += "Title: " + n.title + "\nContent: " + n.content + "\n\n";
    }
    return answer_question(question, context);
}
