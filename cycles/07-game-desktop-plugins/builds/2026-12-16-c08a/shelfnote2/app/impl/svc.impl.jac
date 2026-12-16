impl guard(given: str) {
    if not admits(given) {
        raise RemoteRejected(detail="this call does not come from a Shelfnote window");
    }
}

impl refused(e: Exception) -> RemoteRejected {
    if isinstance(e, KeyError) {
        return RemoteRejected(detail="that is no longer there");
    }
    return RemoteRejected(detail=str(e));
}

impl list_shelves(k: str) -> list[Shelf] {
    guard(k);
    return books.shelves();
}

impl make_shelf(k: str, name: str) -> Shelf {
    guard(k);
    try {
        made = books.add_shelf(name);
    } except ValueError as e {
        raise refused(e);
    }
    books.set_setting("shelf", str(made.id));
    changed();
    return made;
}

impl rename_shelf(k: str, id: int, name: str) -> Shelf {
    guard(k);
    try {
        renamed = books.rename_shelf(id, name);
    } except (ValueError, KeyError) as e {
        raise refused(e);
    }
    changed();
    return renamed;
}

impl remove_shelf(k: str, id: int) {
    guard(k);
    try {
        held = [n.id for n in books.notes(id)];
        books.delete_shelf(id);
        for nid in held {
            soon(lambda { close_note(nid); });
        }
    } except KeyError as e {
        raise refused(e);
    }
    changed();
}

impl chosen_shelf(k: str) -> int {
    guard(k);
    return int(books.setting("shelf", "0"));
}

impl choose_shelf(k: str, id: int) {
    guard(k);
    books.set_setting("shelf", str(id));
}

impl shelf_notes(k: str, shelf_id: int) -> list[Note] {
    guard(k);
    return books.notes(shelf_id);
}

impl find_notes(k: str, words: str) -> list[Note] {
    guard(k);
    return books.search(words);
}

impl make_note(k: str, shelf_id: int) -> Note {
    guard(k);
    try {
        home = shelf_id or books.first_shelf().id;
        made = books.add_note(home);
    } except KeyError as e {
        raise refused(e);
    }
    soon(lambda { show_note(made.id); });
    changed();
    return made;
}

impl remove_note(k: str, id: int) {
    guard(k);
    try {
        books.delete_note(id);
    } except KeyError as e {
        raise refused(e);
    }
    soon(lambda { close_note(id); });
    changed();
}

impl open_note(k: str, id: int) {
    guard(k);
    if not books.has_note(id) {
        raise refused(KeyError(id));
    }
    soon(lambda { show_note(id); });
}

impl read_note(k: str, id: int) -> Note {
    guard(k);
    try {
        return books.note(id);
    } except KeyError as e {
        raise refused(e);
    }
}

impl save_note(k: str, id: int, title: str, text: str) -> Note {
    guard(k);
    try {
        was = books.note(id);
        saved = books.edit_note(id, title, text);
    } except KeyError as e {
        raise refused(e);
    }
    if saved.changed != was.changed {
        soon(lambda { retitle_note(id, saved.title); });
        changed();
    }
    return saved;
}

impl move_note(k: str, id: int, shelf_id: int) -> Note {
    guard(k);
    try {
        moved = books.move_note(id, shelf_id);
    } except KeyError as e {
        raise refused(e);
    }
    changed();
    return moved;
}

impl closed_note(k: str, id: int) {
    guard(k);
    soon(lambda { let_close(id); });
}

impl note_files(k: str, note_id: int) -> list[Attachment] {
    guard(k);
    return books.attachments(note_id);
}

impl open_file(k: str, id: int) {
    guard(k);
    try {
        path = books.attachment_path(id);
    } except KeyError as e {
        raise refused(e);
    }
    if not os.path.isfile(path) {
        raise RemoteRejected(detail="the attached copy is missing from Shelfnote's data");
    }
    try {
        open_with_system(path);
    } except OSError as e {
        raise refused(e);
    }
}

impl remove_file(k: str, id: int) {
    guard(k);
    try {
        books.detach(id);
    } except KeyError as e {
        raise refused(e);
    }
    changed();
}
