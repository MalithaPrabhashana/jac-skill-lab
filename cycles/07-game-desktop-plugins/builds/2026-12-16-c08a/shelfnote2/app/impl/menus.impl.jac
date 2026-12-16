impl build_menus(recent: list[Note]) -> list[Menu] {
    opened: list[Item] = [Item(title=recent_label(n), told=f"{RECENT_TOLD}{n.id}") for n in recent];
    if not opened {
        opened = [Item(title="No Recent Notes", told="none", off=True)];
    }
    file = Menu(
        title="&File",
        items=[
            Item(title="&New Note", told="new-note", key="Mod+N"),
            Item(title="New &Shelf", told="new-shelf", key="Mod+Shift+N"),
            Item(),
            Item(title="Open &Recent", items=opened),
            Item(),
            Item(title="Show S&helves", told="main", key="Mod+1"),
            Item(title="&Close Window", role="close", key="Mod+W"),
            Item(),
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
    view = [m for m in webwindow.standard_menus() if m.title.replace("&", "") == "View"];
    windows = Menu(
        title="&Window", role="window", items=[Item(role="minimize"), Item(role="maximize")]
    );
    return [file, edit] + view + [windows];
}

impl recent_label(n: Note) -> str {
    clean = " ".join(n.title.split()) or "Untitled";
    if len(clean) > LABEL_LONGEST {
        clean = clean[:LABEL_LONGEST - 1].rstrip() + "…";
    }
    return clean.replace("&", "&&");
}

impl recent_told(told: str) -> int {
    if not told.startswith(RECENT_TOLD) {
        return 0;
    }
    rest = told[len(RECENT_TOLD):];
    return int(rest) if rest.isdigit() else 0;
}

impl recent_signature(recent: list[Note]) -> list[str] {
    return [f"{n.id}:{n.title}" for n in recent];
}
