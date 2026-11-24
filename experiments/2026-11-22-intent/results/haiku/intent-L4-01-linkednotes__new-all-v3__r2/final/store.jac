import from jaclang.byllm.lib { OutputConversionError }

node User {
    has username: str,
        email: str,
        password_hash: str,
        created_at: float;
}

node Note {
    has title: str,
        content: str,
        created_at: float,
        updated_at: float,
        user_id: str;
}

edge NoteLink: Note --> Note {
    has description: str = "";
}

obj NoteInfo {
    has id: str;
    has title: str;
    has content: str;
    has created_at: float;
    has updated_at: float;
}

obj UserInfo {
    has id: str;
    has username: str;
    has email: str;
}

obj RelatedNote {
    has id: str;
    has title: str;
    has distance: int;
}

obj SummaryResponse {
    has summary: str;
}

obj QAResponse {
    has answer: str;
}

def:pub hash_password(password: str) -> str {
    import hashlib;
    return hashlib.sha256(password.encode()).hexdigest();
}

def:pub signup(username: str, email: str, password: str) -> UserInfo | None {
    import time;
    if not username.strip() or not email.strip() or not password.strip() {
        return None;
    }

    for user in [root -->][?:User] {
        if user.username == username or user.email == email {
            return None;
        }
    }

    new_user: User = root ++> User(
        username=username,
        email=email,
        password_hash=hash_password(password),
        created_at=time.time()
    );
    return UserInfo(id=jid(new_user), username=new_user.username, email=new_user.email);
}

def:pub login(username: str, password: str) -> UserInfo | None {
    for user in [root -->][?:User] {
        if user.username == username and user.password_hash == hash_password(password) {
            return UserInfo(id=jid(user), username=user.username, email=user.email);
        }
    }
    return None;
}

def:pub get_user(user_id: str) -> UserInfo | None {
    for user in [root -->][?:User] {
        if jid(user) == user_id {
            return UserInfo(id=jid(user), username=user.username, email=user.email);
        }
    }
    return None;
}

def:pub create_note(user_id: str, title: str, content: str) -> NoteInfo | None {
    import time;
    if not title.strip() or not user_id.strip() {
        return None;
    }

    user: User | None = None;
    for u in [root -->][?:User] {
        if jid(u) == user_id {
            user = u;
            break;
        }
    }
    if user is None {
        return None;
    }

    now = time.time();
    new_note: Note = root ++> Note(
        title=title,
        content=content,
        created_at=now,
        updated_at=now,
        user_id=user_id
    );
    return NoteInfo(
        id=jid(new_note),
        title=new_note.title,
        content=new_note.content,
        created_at=new_note.created_at,
        updated_at=new_note.updated_at
    );
}

def:pub get_note(note_id: str, user_id: str) -> NoteInfo | None {
    for note in [root -->][?:Note] {
        if jid(note) == note_id and note.user_id == user_id {
            return NoteInfo(
                id=jid(note),
                title=note.title,
                content=note.content,
                created_at=note.created_at,
                updated_at=note.updated_at
            );
        }
    }
    return None;
}

def:pub list_user_notes(user_id: str) -> list[NoteInfo] {
    result: list[NoteInfo] = [];
    for note in [root -->][?:Note] {
        if note.user_id == user_id {
            result.append(NoteInfo(
                id=jid(note),
                title=note.title,
                content=note.content,
                created_at=note.created_at,
                updated_at=note.updated_at
            ));
        }
    }
    return result;
}

def:pub update_note(note_id: str, user_id: str, title: str, content: str) -> NoteInfo | None {
    import time;
    for note in [root -->][?:Note] {
        if jid(note) == note_id and note.user_id == user_id {
            note.title = title;
            note.content = content;
            note.updated_at = time.time();
            return NoteInfo(
                id=jid(note),
                title=note.title,
                content=note.content,
                created_at=note.created_at,
                updated_at=note.updated_at
            );
        }
    }
    return None;
}

def:pub delete_note(note_id: str, user_id: str) -> bool {
    for note in [root -->][?:Note] {
        if jid(note) == note_id and note.user_id == user_id {
            del note;
            return True;
        }
    }
    return False;
}

def:pub link_notes(from_id: str, to_id: str, user_id: str, description: str = "") -> bool {
    from_note: Note | None = None;
    to_note: Note | None = None;

    for note in [root -->][?:Note] {
        if jid(note) == from_id and note.user_id == user_id {
            from_note = note;
        }
        if jid(note) == to_id and note.user_id == user_id {
            to_note = note;
        }
    }

    if from_note is None or to_note is None {
        return False;
    }

    from_note ++> to_note |> NoteLink(description=description);
    return True;
}

def:pub unlink_notes(from_id: str, to_id: str, user_id: str) -> bool {
    from_note: Note | None = None;
    to_note: Note | None = None;

    for note in [root -->][?:Note] {
        if jid(note) == from_id and note.user_id == user_id {
            from_note = note;
        }
        if jid(note) == to_id and note.user_id == user_id {
            to_note = note;
        }
    }

    if from_note is None or to_note is None {
        return False;
    }

    for edge in [from_note --> to_note] {
        if edge[0] is to_note {
            del edge[1];
        }
    }
    return True;
}

def:pub get_note_links(note_id: str, user_id: str) -> list[NoteInfo] {
    note: Note | None = None;
    for n in [root -->][?:Note] {
        if jid(n) == note_id and n.user_id == user_id {
            note = n;
            break;
        }
    }

    if note is None {
        return [];
    }

    result: list[NoteInfo] = [];
    for linked_note in [note -->][?:Note] {
        result.append(NoteInfo(
            id=jid(linked_note),
            title=linked_note.title,
            content=linked_note.content,
            created_at=linked_note.created_at,
            updated_at=linked_note.updated_at
        ));
    }
    return result;
}

walker GetRelatedNotes {
    has user_id: str,
        reports: list[RelatedNote] = [];

    can start with Note entry {
        for linked in [here -->][?:Note] {
            if linked.user_id == self.user_id {
                report RelatedNote(id=jid(linked), title=linked.title, distance=1);
            }
        }
    }
}

def:pub get_related_notes(note_id: str, user_id: str) -> list[RelatedNote] {
    for note in [root -->][?:Note] {
        if jid(note) == note_id and note.user_id == user_id {
            res = note spawn GetRelatedNotes(user_id=user_id);
            return [r for r in res.reports if jid(note) != r.id];
        }
    }
    return [];
}

def:pub summarize_note(content: str) -> SummaryResponse by llm();
sem summarize_note = "Summarize the following note content in 2-3 sentences. Keep it concise and focus on the main points.";
sem summarize_note.content = "The note content to summarize.";

def:pub answer_question(notes_context: str, question: str) -> QAResponse by llm();
sem answer_question = "Answer the following question based only on the provided notes context. If the answer cannot be found in the notes, say so clearly.";
sem answer_question.notes_context = "The user's notes to search through for context.";
sem answer_question.question = "The question to answer.";
