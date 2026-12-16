impl start(at: str, granted: str) {
    grant(at, granted);
    show_main();
}

impl grant(at: str, granted: str) {
    base = at;
    key = granted;
}

impl admits(given: str) -> bool {
    return key != "" and secrets.compare_digest(given, key);
}

impl page_url(path: str) -> str {
    return f"{base}{path}?k={key}";
}

impl window_name(note_id: int) -> str {
    return f"note-{note_id}";
}

impl window_title(title: str) -> str {
    clean = " ".join(title.split());
    return clean or "Untitled";
}

impl show_main(intent: str = "") {
    w = main_window;
    if w is None {
        w = Window(
            url=page_url("/") + (f"&do={intent}" if intent else ""),
            title="Shelfnote",
            width=980,
            height=660,
            min_width=720,
            min_height=480,
            name="main",
            menus=current_menus(),
            chosen=chosen,
            closing=main_closing,
            dropped=main_dropped,
        );
        main_window = w;
        w.open();
    } else {
        w.open();
        if intent {
            w.tell(intent);
        }
    }
    w.front();
}

impl main_closing(window: Window) -> bool {
    main_window = None;
    return True;
}

impl show_note(id: int) {
    if not books.has_note(id) {
        return;
    }
    books.opened(id);
    refresh_menus();
    w = note_windows.get(id, None);
    if w is None {
        made = Window(
            url=page_url(f"/note/{id}"),
            title=window_title(books.note(id).title),
            width=600,
            height=540,
            min_width=420,
            min_height=360,
            name=window_name(id),
            menus=current_menus(),
            chosen=chosen,
            closing=note_closing,
            dropped=note_dropped,
        );
        note_windows[id] = made;
        made.open();
        made.front();
    } else {
        w.open();
        w.front();
    }
}

impl note_closing(window: Window) -> bool {
    id = note_of(window);
    if id == 0 or id in closing_asked {
        return True;
    }
    closing_asked.add(id);
    window.tell("closing");
    threading.Timer(CLOSE_WAIT, lambda { soon(lambda { let_close(id); }); }).start();
    return False;
}

impl note_of(window: Window) -> int {
    for (id, w) in note_windows.items() {
        if w is window {
            return id;
        }
    }
    return 0;
}

impl let_close(id: int) {
    closing_asked.discard(id);
    w = note_windows.pop(id, None);
    if w is not None {
        w.close();
    }
    refresh_menus();
}

impl close_note(id: int) {
    let_close(id);
}

impl retitle_note(id: int, title: str) {
    w = note_windows.get(id, None);
    if w is not None {
        w.retitle(window_title(title));
    }
}

impl chosen(window: Window, told: str) {
    id = recent_told(told);
    if id {
        show_note(id);
    } elif told == "new-note" {
        new_note_here();
    } elif told == "new-shelf" {
        show_main("new-shelf");
    } elif told == "find" {
        show_main("find");
    } elif told == "main" {
        show_main();
    }
}

impl new_note_here {
    wanted = int(books.setting("shelf", "0") or "0");
    home = [s for s in books.shelves() if s.id == wanted];
    made = books.add_note(home[0].id if home else books.first_shelf().id);
    show_note(made.id);
    tell_all("changed");
}

impl current_menus -> list[Menu] {
    recent = books.recent();
    menus_shown = recent_signature(recent);
    return build_menus(recent);
}

impl refresh_menus {
    recent = books.recent();
    if recent_signature(recent) == menus_shown {
        return;
    }
    bar = current_menus();
    for w in open_windows() {
        w.set_menus(bar);
    }
}

impl note_dropped(window: Window, paths: list[str]) {
    id = note_of(window);
    if not id {
        return;
    }
    refused = attach_all(id, paths);
    window.tell("attached", {"added": len(paths) - len(refused), "refused": refused});
    tell_all("changed");
}

impl main_dropped(window: Window, paths: list[str]) {
    window.tell("dropped-here");
}

impl attach_all(note_id: int, paths: list[str]) -> list[str] {
    refused: list[str] = [];
    for path in paths {
        try {
            books.attach(note_id, path);
        } except (ValueError, OSError, KeyError) {
            refused.append(os.path.basename(path.rstrip("/\\")) or path);
        }
    }
    return refused;
}

impl opener_for(platform: str) -> list[str] {
    if platform == "darwin" {
        return ["open"];
    }
    if platform == "win32" {
        return ["explorer"];
    }
    return ["xdg-open"];
}

impl open_with_system(path: str) {
    try {
        subprocess.run(
            opener_for(sys.platform) + [path],
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=20,
        );
    } except subprocess.TimeoutExpired {}
}

impl soon(does: Callable[[], None]) {
    webwindow.later(does);
}

impl changed {
    soon(
        lambda {
            tell_all("changed");
            refresh_menus();
        },
    );
}

impl tell_all(what: str, value: any = None) {
    for w in open_windows() {
        w.tell(what, value);
    }
}

impl open_windows -> list[Window] {
    found: list[Window] = [];
    w = main_window;
    if w is not None {
        found.append(w);
    }
    for nw in note_windows.values() {
        found.append(nw);
    }
    return found;
}
