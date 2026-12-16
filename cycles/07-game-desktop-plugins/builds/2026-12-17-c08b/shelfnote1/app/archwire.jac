graph layers {
    """What Shelfnote keeps, and how it hands a kept file to the system."""
    layer kept { store | system; }

    """The program's side: the windows, their menus, and what their pages ask of it."""
    layer desk { menus | windows | api; }

    """The windows' pages: the main window, a note's window, and how they write times and sizes."""
    layer site { web | pages.index | pages.note | ui.format; }

    model | main;
}

graph spaces {
    space desk: native { entry main; store | system | menus | windows | api; }
    space site: browser { entry web; pages.* | ui.*; }

    app shelfnote { run desk; serve site; }
}

graph import {
    edge Types: model --> kept | desk | site;
    edge Kept: kept --> desk;
    edge Desk: desk --> site | main;

    model ++> store | api { Shelf, NoteInfo, Note, Attachment }
    model ++> menus { NoteInfo }
    model ++> pages.index { Shelf, NoteInfo }
    model ++> pages.note { Shelf, Attachment }
    store ++> api | windows { shared_store }
    system ++> api { open_in_system }
    menus ++> windows { menus_for }
    windows ++> api { tell_all, show_note, note_saved_to_close, notes_gone }
    windows ++> main { start }
    api ++> pages.index {
        list_shelves,
        add_shelf,
        rename_shelf,
        delete_shelf,
        shelf_notes,
        find_notes,
        add_note,
        open_note,
    }
    api ++> pages.note {
        list_shelves,
        get_note,
        save_note,
        move_note,
        delete_note,
        note_window_done,
        list_attachments,
        open_attachment,
        remove_attachment,
    }
    ui.format ++> pages.index { when }
    ui.format ++> pages.note { when, size_label }
}
