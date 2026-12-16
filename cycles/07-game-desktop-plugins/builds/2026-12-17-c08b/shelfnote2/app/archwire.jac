graph layers {
    model | store | shell | api | main | web | pages.index | pages.note;
}

graph spaces {
    space desk: native { entry main; store | shell | api; }
    space ui: browser { entry web; pages.*; }

    app shelfnote { run desk, ui; }
}

graph import {
    model ++> [
        store { Shelf, Note, Attachment },
        api { Shelf, Note, Done, Attachment },
        pages.index { Shelf, Note },
        pages.note { Shelf, Attachment },
        shell { Note },
    ]
    store ++> shell { Store, open_store, default_home, drop_problem }
    shell ++> api {
        the_store,
        changed,
        on_main,
        open_note_window,
        close_note_windows,
        saved_and_closing,
        open_in_system,
        allowed,
    }
    shell ++> main { launch }
    web ++> pages.index | pages.note { access_key }
    api ++> pages.index {
        all_shelves,
        shelf_notes,
        search_notes,
        make_shelf,
        rename_shelf,
        remove_shelf,
        make_note,
        move_note,
        remove_note,
        open_note,
    }
    api ++> pages.note {
        all_shelves,
        read_note,
        save_note,
        move_note,
        remove_note,
        note_closed,
        note_files,
        open_file,
        remove_file,
    }
}
