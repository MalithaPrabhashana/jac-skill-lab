impl refused(e: Exception) -> RemoteRejected {
    return RemoteRejected(space="desk", endpoint="api", detail=str(e).strip("'\""));
}

impl list_shelves -> list[Shelf] {
    return shared_store().shelves();
}

impl add_shelf(name: str) -> Shelf {
    try {
        made = shared_store().add_shelf(name);
    } except ValueError as e {
        raise refused(e);
    }
    tell_all("changed");
    return made;
}

impl rename_shelf(shelf_id: int, name: str) -> Shelf {
    try {
        renamed = shared_store().rename_shelf(shelf_id, name);
    } except (ValueError, KeyError) as e {
        raise refused(e);
    }
    tell_all("changed");
    return renamed;
}

impl delete_shelf(shelf_id: int) {
    s = shared_store();
    going = [n.id for n in s.notes(shelf_id)];
    try {
        s.delete_shelf(shelf_id);
    } except KeyError as e {
        raise refused(e);
    }
    notes_gone(going);
    tell_all("changed");
}

impl shelf_notes(shelf_id: int) -> list[NoteInfo] {
    return shared_store().notes(shelf_id);
}

impl find_notes(words: str) -> list[NoteInfo] {
    return shared_store().search(words);
}

impl add_note(shelf_id: int) -> Note {
    s = shared_store();
    made = s.add_note(s.shelf_for_new_note(shelf_id), "", "");
    tell_all("changed");
    return made;
}

impl get_note(note_id: int) -> Note | None {
    return shared_store().note(note_id);
}

impl save_note(note_id: int, title: str, text: str) -> Note {
    try {
        saved = shared_store().edit_note(note_id, title, text);
    } except KeyError as e {
        raise refused(e);
    }
    tell_all("changed");
    return saved;
}

impl move_note(note_id: int, shelf_id: int) -> Note {
    try {
        moved = shared_store().move_note(note_id, shelf_id);
    } except KeyError as e {
        raise refused(e);
    }
    tell_all("changed");
    return moved;
}

impl delete_note(note_id: int) {
    try {
        shared_store().delete_note(note_id);
    } except KeyError as e {
        raise refused(e);
    }
    notes_gone([note_id]);
    tell_all("changed");
}

impl open_note(note_id: int) -> bool {
    if shared_store().note(note_id) is None {
        return False;
    }
    return show_note(note_id);
}

impl note_window_done(note_id: int) {
    note_saved_to_close(note_id);
}

impl list_attachments(note_id: int) -> list[Attachment] {
    return shared_store().attachments(note_id);
}

impl open_attachment(attachment_id: int) {
    try {
        open_in_system(shared_store().attachment_path(attachment_id));
    } except (KeyError, OSError) as e {
        raise refused(e);
    }
}

impl remove_attachment(attachment_id: int) {
    try {
        shared_store().remove_attachment(attachment_id);
    } except KeyError as e {
        raise refused(e);
    }
    tell_all("changed");
}
