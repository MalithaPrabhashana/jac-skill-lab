graph layers {
    """What Shelfnote keeps: its data types and the store that holds them."""
    layer data { model | store; }
    """The desktop program: its windows, and the calls their pages make."""
    layer program { main | desk | svc | menus; }
    """The windows' pages, drawn in the platform's own web view."""
    layer views { web | ui.common | pages.index | pages.note; }
}

graph spaces {
    space shelfnote: native { entry main; desk | svc | store; }
    space screens: browser { entry web; pages.* | ui.*; }

    app shelfnote { run shelfnote; serve screens; }
}

graph import {
    edge Data: data --> program | views;
    edge Program: program --> views;

    model ++> store { Shelf, Note, Attachment }
    model ++> svc { Shelf, Note, Attachment }
    model ++> menus { Note }
    model ++> pages.index { Shelf, Note }
    model ++> pages.note { Shelf, Attachment }
    store ++> desk { Store }
    menus ++> desk { build_menus, recent_told, recent_signature }
    store ++> main { data_dir }
    desk ++> main { books, start }
    desk ++> svc {
        books,
        admits,
        changed,
        soon,
        show_note,
        close_note,
        let_close,
        retitle_note,
        open_with_system,
    }
    include desk ++> svc { grant }
    svc ++> pages.index {
        list_shelves,
        make_shelf,
        rename_shelf,
        remove_shelf,
        chosen_shelf,
        choose_shelf,
        shelf_notes,
        find_notes,
        make_note,
        remove_note,
        open_note,
    }
    svc ++> pages.note {
        list_shelves,
        remove_note,
        read_note,
        save_note,
        move_note,
        closed_note,
        note_files,
        open_file,
        remove_file,
    }
    ui.common ++> pages.index {
        window_key,
        when,
        hear,
        unhear,
        failure,
        untitled,
        first_line,
        later_focus,
        window_intent,
    }
    ui.common ++> pages.note { window_key, when, hear, unhear, failure, untitled, size_text }
}
