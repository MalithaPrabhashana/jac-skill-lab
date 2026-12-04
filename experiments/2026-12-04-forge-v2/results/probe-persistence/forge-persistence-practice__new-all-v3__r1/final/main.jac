import from "@jac/runtime" { JsxElement, JsxPage, JsxLayout }

node Note {
    has title: str;
    has text: str;
    has created_at: int;
    has updated_at: int;
    has is_favorite: bool = False;
}

def:protect get_timestamp() -> int {
    return 1;
}

def:protect create_note(title: str, text: str) -> Note {
    note = root ++> Note(
        title=title,
        text=text,
        created_at=0,
        updated_at=0
    );
    return note;
}

def:protect update_note(note_id: str, title: str, text: str) -> Note {
    note: Note | None = None;
    for n in [root -->][?:Note] {
        if str(n) == note_id {
            n.title = title;
            n.text = text;
            note = n;
        }
    }
    if note is not None {
        return note;
    }
    return Note(title="", text="", created_at=0, updated_at=0);
}

def:protect toggle_favorite(note_id: str) -> Note {
    note: Note | None = None;
    for n in [root -->][?:Note] {
        if str(n) == note_id {
            n.is_favorite = not n.is_favorite;
            note = n;
        }
    }
    if note is not None {
        return note;
    }
    return Note(title="", text="", created_at=0, updated_at=0);
}

def:protect delete_note(note_id: str) -> bool {
    success: bool = False;
    for n in [root -->][?:Note] {
        if str(n) == note_id {
            del [edge root --> n];
            success = True;
        }
    }
    return success;
}

walker:protect ListNotes {
    can step with Note entry {
        report here;
    }
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
