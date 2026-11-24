import from models { User, Note, Authored, LinkedTo }
import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");
glob current_user: User | None = None;

def:pub hash_password(password: str) -> str {
    return password;
}

def:pub signup(username: str, password: str) -> bool {
    if not username.strip() or not password.strip() {
        return False;
    }
    for u in [root -->][?:User] {
        if u.username == username {
            return False;
        }
    }
    user = User(username=username, password_hash=hash_password(password));
    root ++> user;
    return True;
}

def:pub login(username: str, password: str) -> bool {
    for u in [root -->][?:User] {
        if u.username == username and u.password_hash == hash_password(password) {
            current_user = u;
            return True;
        }
    }
    return False;
}

def:pub logout {
    current_user = None;
}

def:pub get_current_user -> User | None {
    return current_user;
}

def:pub get_user_notes -> list[Note] {
    if current_user is None {
        return [];
    }
    return [current_user ->:Authored:->];
}

def:pub add_note(title: str, content: str) -> Note | None {
    if current_user is None or not title.strip() {
        return None;
    }
    now = 1700000000;
    note = Note(title=title, content=content, created_at=now, updated_at=now);
    root ++> note;
    current_user +>:Authored:+> note;
    return note;
}

def:pub update_note(note_id: str, title: str, content: str) -> bool {
    if current_user is None {
        return False;
    }
    for n in [current_user ->:Authored:->] {
        if jid(n) == note_id {
            n.title = title;
            n.content = content;
            n.updated_at = 1700000000;
            return True;
        }
    }
    return False;
}

def:pub delete_note(note_id: str) -> bool {
    if current_user is None {
        return False;
    }
    for n in [current_user ->:Authored:->] {
        if jid(n) == note_id {
            del [edge current_user ->:Authored:-> n];
            del n;
            return True;
        }
    }
    return False;
}

def:pub get_note(note_id: str) -> Note | None {
    if current_user is None {
        return None;
    }
    for n in [current_user ->:Authored:->] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:pub link_notes(from_id: str, to_id: str, desc: str = "") -> bool {
    if current_user is None {
        return False;
    }
    from_note: Note | None = None;
    to_note: Note | None = None;

    for n in [current_user ->:Authored:->] {
        if jid(n) == from_id {
            from_note = n;
        }
        if jid(n) == to_id {
            to_note = n;
        }
    }

    if from_note is None or to_note is None {
        return False;
    }

    from_note +>:LinkedTo(description=desc):+> to_note;
    return True;
}

def:pub unlink_notes(from_id: str, to_id: str) -> bool {
    if current_user is None {
        return False;
    }
    for n in [current_user ->:Authored:->] {
        if jid(n) == from_id {
            del [edge n ->:LinkedTo:->];
            return True;
        }
    }
    return False;
}

walker GetRelatedNotes {
    has seen: list[Note] = [];
    has depth: int = 0;

    can step with Note entry {
        if here in self.seen or self.depth > 2 {
            skip;
        }
        self.seen.append(here);
        self.depth = self.depth + 1;
        visit [here ->:LinkedTo:->];
        visit [here <-:LinkedTo:<-];
        self.depth = self.depth - 1;
    }
}

def:pub get_related_notes(note_id: str) -> list[Note] {
    if current_user is None {
        return [];
    }
    note: Note | None = None;
    for n in [current_user ->:Authored:->] {
        if jid(n) == note_id {
            note = n;
            break;
        }
    }

    if note is None {
        return [];
    }

    w = GetRelatedNotes();
    note spawn w;
    related: list[Note] = [];
    for nn in w.seen {
        if nn != note {
            related.append(nn);
        }
    }
    return related;
}

def:pub summarize_note(content: str) -> str by llm();

sem summarize_note = "Create a brief one-paragraph summary of the given note content.";
sem summarize_note.content = "The full text content of the note to summarize.";

def:pub answer_question(content: str, question: str) -> str by llm();

sem answer_question = "Answer a question based on the provided note content.";
sem answer_question.content = "The full text content of the note to answer questions about.";
sem answer_question.question = "The question to answer based on the note content.";
