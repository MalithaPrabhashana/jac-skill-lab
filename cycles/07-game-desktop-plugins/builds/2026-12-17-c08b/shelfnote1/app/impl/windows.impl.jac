impl heard_address(at: str) {
    base = f"http://{at}";
    listening.set();
}

impl serving {
    serve("127.0.0.1:0", heard_address);
}

impl start {
    threading.Thread(target=serving, daemon=True).start();
    if not listening.wait(60.0) {
        print("shelfnote: its server did not start", file=sys.stderr);
        sys.exit(1);
    }
    try {
        open_main("");
    } except OSError as e {
        print(f"shelfnote: no window: {e}", file=sys.stderr);
        sys.exit(1);
    }
    windowed = True;
    webwindow.run();
    windowed = False;
    stop_serving();
}

impl current_menus -> list[Menu] {
    return menus_for(shared_store().recent());
}

impl refresh_menus {
    menus = current_menus();
    for w in open_windows() {
        w.set_menus(menus);
    }
}

impl open_main(asked: str) {
    found = main_window;
    if found is not None {
        found.open();
        if asked {
            found.tell(asked);
        }
        return;
    }
    made = Window(
        url=base + (f"/?do={asked}" if asked else "/"),
        title="Shelfnote",
        name="main",
        width=960,
        height=640,
        min_width=640,
        min_height=420,
        menus=current_menus(),
        chosen=chosen,
        closing=main_closing,
        dropped=ignore_drop,
    );
    main_window = made;
    made.open();
}

impl main_closing(window: Window) -> bool {
    main_window = None;
    return True;
}

impl open_note(note_id: int) {
    s = shared_store();
    if s.note(note_id) is None {
        refresh_menus();
        return;
    }
    s.opened(note_id);
    found = note_windows.get(note_id);
    if found is not None {
        found.front();
    } else {
        made = Window(
            url=f"{base}/note/{note_id}",
            title="Note",
            name=f"note-{note_id}",
            width=560,
            height=540,
            min_width=420,
            min_height=360,
            titled_by_page=True,
            menus=current_menus(),
            chosen=chosen,
            closing=note_closing,
            dropped=note_dropped,
        );
        note_windows[note_id] = made;
        made.open();
    }
    refresh_menus();
}

impl chosen(window: Window, told: str) {
    if told == "new-note" {
        new_note_from(window);
    } elif told == "new-shelf" or told == "find" {
        open_main(told);
    } elif told == "clear-recent" {
        shared_store().clear_recent();
        refresh_menus();
    } elif told.startswith("recent:") {
        open_note(int(told.removeprefix("recent:")));
    }
}

impl new_note_from(window: Window) {
    note_id = note_of(window);
    found = main_window;
    if note_id == 0 and found is not None {
        found.front();
        found.tell("new-note");
        return;
    }
    s = shared_store();
    was = s.note(note_id);
    shelf_id = s.shelf_for_new_note(was.shelf_id if was is not None else 0);
    made = s.add_note(shelf_id, "", "");
    open_note(made.id);
    tell_all("changed");
}

impl note_of(window: Window) -> int {
    for (note_id, w) in note_windows.items() {
        if w is window {
            return note_id;
        }
    }
    return 0;
}

impl note_closing(window: Window) -> bool {
    note_id = note_of(window);
    if note_id == 0 {
        return True;
    }
    window.tell("closing");
    def overdue {
        webwindow.later(lambda { close_note(note_id); });
    }
    timer = threading.Timer(CLOSE_WAIT, overdue);
    timer.daemon = True;
    timer.start();
    return False;
}

impl close_note(note_id: int) {
    found = note_windows.get(note_id);
    if found is not None {
        del note_windows[note_id];
        found.close();
    }
}

impl open_windows -> list[Window] {
    found = main_window;
    mains: list[Window] = [found] if found is not None else [];
    return mains + list(note_windows.values());
}

impl on_loop(does: Callable[[], None]) -> bool {
    if not windowed {
        return False;
    }
    webwindow.later(does);
    return True;
}

impl tell_all(what: str) {
    def telling {
        for w in open_windows() {
            w.tell(what);
        }
        refresh_menus();
    }
    on_loop(telling);
}

impl show_note(note_id: int) -> bool {
    return on_loop(lambda { open_note(note_id); });
}

impl note_saved_to_close(note_id: int) {
    on_loop(lambda { close_note(note_id); });
}

impl notes_gone(note_ids: list[int]) {
    def closing_them {
        for note_id in note_ids {
            close_note(note_id);
        }
    }
    on_loop(closing_them);
}

impl ignore_drop(window: Window, paths: list[str]) {
    window.front();
}

impl note_dropped(window: Window, paths: list[str]) {
    note_id = note_of(window);
    if note_id == 0 or not paths {
        return;
    }
    window.tell("attaching", len(paths));
    def attaching {
        left_out = shared_store().attach_all(note_id, paths);
        def done {
            found = note_windows.get(note_id);
            if found is not None {
                found.tell("attached", {"count": len(paths) - len(left_out), "left_out": left_out});
            }
            tell_all("changed");
        }
        webwindow.later(done);
    }
    threading.Thread(target=attaching, daemon=True).start();
}
