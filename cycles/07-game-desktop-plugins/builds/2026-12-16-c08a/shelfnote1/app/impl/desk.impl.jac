impl data_home -> str {
    asked = os.environ.get("SHELFNOTE_DATA", "");
    if asked {
        return os.path.abspath(os.path.expanduser(asked));
    }
    if sys.platform == "darwin" {
        return os.path.expanduser("~/Library/Application Support/Shelfnote");
    }
    if sys.platform.startswith("win") {
        return os.path.join(os.environ.get("APPDATA", os.path.expanduser("~")), "Shelfnote");
    }
    share = os.environ.get("XDG_DATA_HOME", "") or os.path.expanduser("~/.local/share");
    return os.path.join(share, "shelfnote");
}

impl start(home: str, url: str) {
    library = open_library(home);
    base_url = url.rstrip("/");
}

impl on_loop(does: Callable[[], None]) {
    webwindow.later(does);
}

impl open_main(query: str = "") {
    if main_window is not None {
        main_window.front();
        return;
    }
    made = Window(
        url=base_url + "/" + query,
        title="Shelfnote",
        width=800,
        height=560,
        min_width=640,
        min_height=420,
        name="main",
        menus=current_menus(),
        chosen=heard,
        closing=main_closing,
        dropped=main_dropped,
    );
    main_window = made;
    made.open();
}

impl main_closing(window: Window) -> bool {
    main_window = None;
    return True;
}

impl note_of(window: Window) -> str {
    for (note_id, shown) in note_windows.items() {
        if shown is window {
            return note_id;
        }
    }
    return "";
}

impl show_note(note_id: str) {
    def shows {
        if note_id in note_windows {
            note_windows[note_id].front();
            return;
        }
        made = Window(
            url=f"{base_url}/note/{note_id}",
            title="Note",
            width=560,
            height=560,
            min_width=420,
            min_height=360,
            titled_by_page=True,
            name=f"note-{note_id}",
            menus=current_menus(),
            chosen=heard,
            closing=note_closing,
            dropped=note_dropped,
        );
        note_windows[note_id] = made;
        made.open();
    }
    on_loop(shows);
}

impl note_closing(window: Window) -> bool {
    note_id = note_of(window);
    if not note_id {
        return True;
    }
    note_windows.pop(note_id);
    window.tell("flush");
    def closes {
        window.close();
    }
    def soon {
        on_loop(closes);
    }
    threading.Timer(CLOSE_GRACE, soon).start();
    return False;
}

impl close_notes(note_ids: list[str]) {
    def closes {
        for note_id in note_ids {
            if note_id in note_windows {
                note_windows.pop(note_id).close();
            }
        }
    }
    on_loop(closes);
}

impl tell_all(what: str, value: any = None) {
    if main_window is not None {
        main_window.tell(what, value);
    }
    for shown in note_windows.values() {
        shown.tell(what, value);
    }
}

impl changed {
    def told {
        menus = current_menus();
        for shown in ([main_window] if main_window is not None else [])
            + list(note_windows.values()) {
            shown.set_menus(menus);
        }
        tell_all("changed");
    }
    on_loop(told);
}

impl recent_title(n: Note) -> str {
    name = n.title.strip() or "Untitled";
    return name if len(name) <= 48 else name[:47] + "…";
}

impl menus_for(recent: list[Note]) -> list[Menu] {
    recent_items = [
        Item(title=recent_title(n).replace("&", "&&"), told=f"recent:{n.id}")
        for n in recent
    ];
    if not recent_items {
        recent_items = [Item(title="No Recent Notes", off=True)];
    }
    file = Menu(
        title="&File",
        items=[
            Item(title="&New Note", told="new-note", key="Mod+N"),
            Item(title="New &Shelf", told="new-shelf", key="Mod+Shift+N"),
            Item(),
            Item(title="Open &Recent", items=recent_items),
            Item(),
            Item(title="&Close Window", role="close", key="Mod+W"),
            Item(role="quit"),
        ],
    );
    edit = Menu(
        title="&Edit",
        items=[
            Item(role="undo"),
            Item(role="redo"),
            Item(),
            Item(role="cut"),
            Item(role="copy"),
            Item(role="paste"),
            Item(role="select-all"),
            Item(),
            Item(title="&Find", told="find", key="Mod+F"),
        ],
    );
    view = Menu(
        title="&View",
        items=[
            Item(role="zoom-reset"),
            Item(role="zoom-in"),
            Item(role="zoom-out"),
            Item(),
            Item(role="full-screen"),
        ],
    );
    win = Menu(
        title="&Window", role="window", items=[Item(role="minimize"), Item(role="maximize")]
    );
    return [file, edit, view, win];
}

impl current_menus -> list[Menu] {
    with lock {
        recent = library.recent_notes();
    }
    return menus_for(recent);
}

impl heard(window: Window, told: str) {
    if told == "new-note" {
        new_note_from(window);
    } elif told == "new-shelf" {
        new_shelf();
    } elif told == "find" {
        find();
    } elif told.startswith("recent:") {
        note_id = told[len("recent:"):];
        with lock {
            known = library.note(note_id) is not None;
            if known {
                library.opened(note_id);
            }
        }
        if known {
            show_note(note_id);
            changed();
        }
    }
}

impl new_note_from(window: Window) {
    with lock {
        shelf = library.shelf_for_new(note_of(window));
        made = library.add_note(shelf.id);
        library.opened(made.id);
    }
    show_note(made.id);
    changed();
}

impl new_shelf {
    with lock {
        made = library.add_shelf("New Shelf");
        library.choose(made.id);
    }
    changed();
    if main_window is None {
        open_main(f"?rename={made.id}");
    } else {
        main_window.front();
        main_window.tell("rename-shelf", made.id);
    }
}

impl find {
    if main_window is None {
        open_main("?find=1");
    } else {
        main_window.front();
        main_window.tell("find");
    }
}

impl note_dropped(window: Window, paths: list[str]) {
    note_id = note_of(window);
    if not note_id {
        return;
    }
    skipped: list[str] = [];
    with lock {
        for path in paths {
            try {
                library.attach(note_id, path);
            } except ValueError {
                skipped.append(os.path.basename(path.rstrip("/\\")) or path);
            } except OSError {
                skipped.append(os.path.basename(path) or path);
            }
        }
    }
    changed();
    if skipped {
        window.tell("not-attached", skipped);
    }
}

impl main_dropped(window: Window, paths: list[str]) {
    window.tell("drop-hint");
}

impl opener(path: str) -> list[str] {
    if sys.platform == "darwin" {
        return ["open", path];
    }
    if sys.platform.startswith("win") {
        return ["cmd", "/c", "start", "", path];
    }
    return ["xdg-open", path];
}

impl open_file(path: str) {
    subprocess.Popen(
        opener(path),
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
    );
}
