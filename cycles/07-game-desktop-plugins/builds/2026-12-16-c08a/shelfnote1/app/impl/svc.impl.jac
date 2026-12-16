impl overview -> Overview {
    with lock {
        return Overview(shelves=library.counted(), chosen=library.chosen);
    }
}

impl notes_on(shelf_id: str) -> list[Note] {
    with lock {
        return library.notes_on(shelf_id);
    }
}

impl search_notes(words: str) -> list[Note] {
    with lock {
        return library.search(words);
    }
}

impl choose_shelf(shelf_id: str) {
    with lock {
        library.choose(shelf_id);
    }
}

impl add_shelf(name: str) -> Shelf {
    with lock {
        made = library.add_shelf(name);
        library.choose(made.id);
    }
    changed();
    return made;
}

impl rename_shelf(shelf_id: str, name: str) -> Shelf {
    with lock {
        done = library.rename_shelf(shelf_id, name);
    }
    changed();
    return done;
}

impl delete_shelf(shelf_id: str) {
    with lock {
        gone = [n.id for n in library.notes_on(shelf_id)];
        library.delete_shelf(shelf_id);
    }
    close_notes(gone);
    changed();
}

impl add_note(shelf_id: str) -> Note {
    with lock {
        made = library.add_note(shelf_id);
        library.opened(made.id);
    }
    changed();
    show_note(made.id);
    return made;
}

impl move_note(note_id: str, shelf_id: str) -> Note {
    with lock {
        moved = library.move_note(note_id, shelf_id);
    }
    changed();
    return moved;
}

impl delete_note(note_id: str) {
    with lock {
        library.delete_note(note_id);
    }
    close_notes([note_id]);
    changed();
}

impl open_note(note_id: str) {
    with lock {
        library.opened(note_id);
    }
    show_note(note_id);
    changed();
}

impl note(note_id: str) -> Note | None {
    with lock {
        return library.note(note_id);
    }
}

impl save_note(note_id: str, title: str, text: str) -> Note {
    with lock {
        before = library.note(note_id);
        was = before.changed if before is not None else 0.0;
        saved = library.edit_note(note_id, title, text);
    }
    if saved.changed != was {
        changed();
    }
    return saved;
}

impl open_attachment(note_id: str, attachment_id: str) {
    with lock {
        path = library.attachment_path(note_id, attachment_id);
    }
    if not os.path.exists(path) {
        raise FileNotFoundError(f"the copy of the attachment is missing: {path}");
    }
    open_file(path);
}

impl remove_attachment(note_id: str, attachment_id: str) -> Note {
    with lock {
        library.detach(note_id, attachment_id);
        left = library.note(note_id);
    }
    changed();
    if left is None {
        raise KeyError(f"no note {note_id}");
    }
    return left;
}
