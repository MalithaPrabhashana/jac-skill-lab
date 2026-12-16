graph layers {
    """What Shelfnote keeps: shelves, notes and attachments, saved to the data directory."""
    layer data { model | store; }
    """The desktop program: its windows and menus, and what their pages may ask of it."""
    layer desktop { desk | svc | main; }
    """The pages the windows show."""
    layer view { web | pages.index | pages.note | ui.when | ui.size; }
}

graph spaces {
    space desk: native { entry main; desk | svc | store; }
    space site: browser { entry web; pages.* | ui.*; }

    app shelfnote { run desk; serve site; }
}

graph import {
    edge Data: data --> desktop | view;
    edge Desktop: desktop --> view;

    model ++> store { Shelf, Note, Attachment }
    model ++> svc { Shelf, Note, Overview }
    model ++> desk { Note }
    store ++> desk { Library, open_library }
    desk ++> svc { library, lock, changed, show_note, close_notes, open_file }
    desk ++> main { data_home, start, open_main, library }
    model ++> pages.index { Shelf, Note }
    svc ++> pages.index {
        overview,
        notes_on,
        search_notes,
        choose_shelf,
        add_shelf,
        rename_shelf,
        delete_shelf,
        add_note,
        move_note,
        delete_note,
        open_note,
    }
    model ++> pages.note { Shelf, Attachment }
    ui.size ++> pages.note { size_text }
    svc ++> pages.note {
        note,
        save_note,
        overview,
        move_note,
        delete_note,
        open_attachment,
        remove_attachment,
    }
    ui.when ++> pages.index | pages.note { when }
}
