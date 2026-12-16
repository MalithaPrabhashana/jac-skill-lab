impl all_shelves(key: str) -> list[Shelf] {
    allowed(key);
    return the_store().shelves();
}

impl shelf_notes(key: str, shelf_id: int) -> list[Note] {
    allowed(key);
    return the_store().notes(shelf_id);
}

impl search_notes(key: str, words: str) -> list[Note] {
    allowed(key);
    return the_store().search(words);
}

impl make_shelf(key: str, name: str) -> Done {
    allowed(key);
    try {
        made = the_store().add_shelf(name);
    } except ValueError as e {
        return Done(problem=str(e));
    }
    changed();
    return Done(id=made.id);
}

impl rename_shelf(key: str, shelf_id: int, name: str) -> Done {
    allowed(key);
    try {
        the_store().rename_shelf(shelf_id, name);
    } except ValueError as e {
        return Done(id=shelf_id, problem=str(e));
    } except KeyError {
        return Done(id=shelf_id, problem="That shelf is gone.");
    }
    changed();
    return Done(id=shelf_id);
}

impl remove_shelf(key: str, shelf_id: int) -> Done {
    allowed(key);
    held = [n.id for n in the_store().notes(shelf_id)];
    try {
        the_store().delete_shelf(shelf_id);
    } except KeyError {
        return Done(id=shelf_id, problem="That shelf is gone.");
    }
    close_note_windows(held);
    changed();
    return Done(id=shelf_id);
}

impl make_note(key: str, shelf_id: int) -> Done {
    allowed(key);
    try {
        made = the_store().add_note(shelf_id);
    } except KeyError {
        return Done(problem="That shelf is gone.");
    }
    changed();
    shown = made.id;
    on_main(lambda { open_note_window(shown); });
    return Done(id=made.id);
}

impl read_note(key: str, note_id: int) -> Note | None {
    allowed(key);
    return the_store().note(note_id);
}

impl save_note(key: str, note_id: int, title: str, text: str) -> Note | None {
    allowed(key);
    try {
        saved = the_store().edit_note(note_id, title, text);
    } except KeyError {
        return None;
    }
    changed();
    return saved;
}

impl move_note(key: str, note_id: int, shelf_id: int) -> Done {
    allowed(key);
    try {
        the_store().move_note(note_id, shelf_id);
    } except KeyError {
        return Done(id=note_id, problem="That note or shelf is gone.");
    }
    changed();
    return Done(id=note_id);
}

impl remove_note(key: str, note_id: int) -> Done {
    allowed(key);
    try {
        the_store().delete_note(note_id);
    } except KeyError {
        return Done(id=note_id, problem="That note is gone.");
    }
    close_note_windows([note_id]);
    changed();
    return Done(id=note_id);
}

impl open_note(key: str, note_id: int) {
    allowed(key);
    on_main(lambda { open_note_window(note_id); });
}

impl note_closed(key: str, note_id: int) {
    allowed(key);
    saved_and_closing(note_id);
}

impl note_files(key: str, note_id: int) -> list[Attachment] {
    allowed(key);
    return the_store().attachments(note_id);
}

impl open_file(key: str, attachment_id: int) -> Done {
    allowed(key);
    found = the_store().attachment(attachment_id);
    if found is None {
        return Done(id=attachment_id, problem="That attachment is gone.");
    }
    return Done(id=attachment_id, problem=open_in_system(found.path));
}

impl remove_file(key: str, attachment_id: int) -> Done {
    allowed(key);
    try {
        the_store().detach(attachment_id);
    } except KeyError {
        return Done(id=attachment_id, problem="That attachment is gone.");
    } except OSError as e {
        return Done(id=attachment_id, problem=f"It could not be removed: {e}");
    }
    return Done(id=attachment_id);
}
