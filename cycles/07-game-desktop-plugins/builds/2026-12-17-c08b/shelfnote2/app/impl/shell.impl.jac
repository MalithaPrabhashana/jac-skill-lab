impl the_store -> Store {
    return kept[0];
}

impl url_of(path: str) -> str {
    joint = "&" if "?" in path else "?";
    return f"http://{address[0]}{path}{joint}k={secret}";
}

impl allowed(key: str) {
    if not hmac.compare_digest(key.encode(), secret.encode()) {
        raise RemoteRejected(detail="Only Shelfnote's own windows may call it.");
    }
}

impl listened(at: str) {
    address.append(at);
    heard_address.set();
}

impl serving {
    serve("127.0.0.1:0", listened);
}

impl launch(args: list[str]) -> int {
    s = open_store(default_home());
    if not s.shelves() {
        s.add_shelf("Notes");
    }
    kept.append(s);
    if len(args) == 2 and args[0] == "--serve" {
        return serve_only(args[1]);
    }
    threading.Thread(target=serving, daemon=True).start();
    if not heard_address.wait(30.0) {
        print("shelfnote: its pages could not be served", file=sys.stderr);
        return 1;
    }
    try {
        show_main();
        webwindow.run();
    } except OSError as e {
        print(f"shelfnote: no window: {e}", file=sys.stderr);
        return 1;
    }
    stop_serving();
    s.close();
    return 0;
}

impl show_main(then: str = "") {
    if main_window {
        main_window[0].open();
        main_window[0].front();
        if then != "" {
            main_window[0].tell(then);
        }
        return;
    }
    w = Window(
        url=url_of("/" if then == "" else f"/?then={then}"),
        title="Shelfnote",
        width=1000,
        height=680,
        min_width=720,
        min_height=480,
        name="main",
        menus=menus_for(the_store().recent()),
        chosen=on_chosen,
        closing=main_closing,
    );
    main_window.append(w);
    w.open();
}

impl main_closing(window: Window) -> bool {
    main_window.clear();
    return True;
}

impl tell_all(what: str) {
    for w in main_window + list(note_windows.values()) {
        w.tell(what);
    }
}

impl on_main(does: Callable[[], None]) {
    webwindow.later(does);
}

impl open_note_window(note_id: int) {
    if note_id in note_windows {
        note_windows[note_id].front();
        return;
    }
    found = the_store().note(note_id);
    if found is None {
        return;
    }
    the_store().opened(note_id);
    w = Window(
        url=url_of(f"/note/{note_id}"),
        title=found.title if found.title.strip() != "" else "Untitled",
        width=560,
        height=520,
        min_width=420,
        min_height=360,
        titled_by_page=True,
        name=f"note-{note_id}",
        menus=menus_for(the_store().recent()),
        chosen=on_chosen,
        closing=note_closing,
        dropped=note_dropped,
    );
    note_windows[note_id] = w;
    w.open();
    refresh_menus();
}

impl note_closing(window: Window) -> bool {
    for (note_id, w) in note_windows.items() {
        if w is window {
            window.tell("closing");
            threading.Timer(2.0, lambda { on_main(lambda { closing_anyway(note_id); }); }).start();
            return False;
        }
    }
    return True;
}

impl closing_anyway(note_id: int) {
    if note_id in note_windows {
        note_windows.pop(note_id).close();
    }
}

impl saved_and_closing(note_id: int) {
    on_main(lambda { closing_anyway(note_id); });
}

impl close_note_windows(note_ids: list[int]) {
    on_main(
        lambda {
            for note_id in note_ids {
                closing_anyway(note_id);
            }
        },
    );
}

impl changed {
    webwindow.later(
        lambda {
            tell_all("changed");
            refresh_menus();
        },
    );
}

impl menu_title(title: str) -> str {
    shown = " ".join(title.split());
    if shown == "" {
        shown = "Untitled";
    }
    if len(shown) > 60 {
        shown = shown[:59] + "…";
    }
    return shown.replace("&", "&&");
}

impl recent_items(recent: list[Note]) -> list[Item] {
    if not recent {
        return [Item(title="No Recent Notes", off=True)];
    }
    return [Item(title=menu_title(n.title), told=f"recent:{n.id}") for n in recent];
}

impl menus_for(recent: list[Note]) -> list[Menu] {
    file = Menu(
        title="&File",
        items=[
            Item(title="&New Note", told="new-note", key="Mod+N"),
            Item(title="New &Shelf", told="new-shelf", key="Mod+Shift+N"),
            Item(),
            Item(title="Show S&helves", told="show-shelves", key="Mod+1"),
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
    opened = Menu(title="Open &Recent", items=recent_items(recent));
    view = Menu(
        title="&View",
        items=[
            Item(role="reload"),
            Item(),
            Item(role="zoom-reset"),
            Item(role="zoom-in"),
            Item(role="zoom-out"),
            Item(),
            Item(role="full-screen"),
        ],
    );
    windows = Menu(
        title="&Window", role="window", items=[Item(role="minimize"), Item(role="maximize")]
    );
    return [file, edit, opened, view, windows];
}

impl refresh_menus {
    recent = the_store().recent();
    said = "\n".join([f"{n.id}:{menu_title(n.title)}" for n in recent]);
    if menus_shown and menus_shown[0] == said {
        return;
    }
    menus_shown.clear();
    menus_shown.append(said);
    for w in main_window + list(note_windows.values()) {
        w.set_menus(menus_for(recent));
    }
}

impl note_of_window(window: Window) -> int {
    for (note_id, w) in note_windows.items() {
        if w is window {
            return note_id;
        }
    }
    return 0;
}

impl ask_main(what: str) {
    show_main(what);
}

impl on_chosen(window: Window, told: str) {
    if told.startswith("recent:") {
        open_note_window(int(told.split(":")[1]));
    } elif told == "new-note" {
        note_id = note_of_window(window);
        if note_id == 0 {
            ask_main("new-note");
            return;
        }
        from_note = the_store().note(note_id);
        if from_note is not None {
            made = the_store().add_note(from_note.shelf_id);
            open_note_window(made.id);
            tell_all("changed");
        }
    } elif told == "new-shelf" {
        ask_main("new-shelf");
    } elif told == "find" {
        ask_main("find");
    } elif told == "show-shelves" {
        show_main();
    }
}

impl serve_only(at: str) -> int {
    serve(
        at,
        lambda (where: str) {
            address.append(where);
            print(f"listening on http://{where}/", flush=True);
            print(f"open {url_of('/')}", flush=True);
        },
    );
    the_store().close();
    return 0;
}

impl note_dropped(window: Window, paths: list[str]) {
    note_id = note_of_window(window);
    if note_id == 0 {
        return;
    }
    try {
        refused = the_store().attach_paths(note_id, paths);
    } except KeyError {
        return;
    }
    window.tell("attached", {"problem": drop_problem(refused)});
}

impl open_in_system(path: str) -> str {
    if not os.path.isfile(path) {
        return "That file is missing from Shelfnote's data.";
    }
    command = ["open", path];
    if sys.platform == "win32" {
        command = ["explorer", path];
    } elif sys.platform != "darwin" {
        command = ["xdg-open", path];
    }
    try {
        subprocess.Popen(command);
    } except OSError as e {
        return f"It could not be opened: {e}";
    }
    return "";
}
