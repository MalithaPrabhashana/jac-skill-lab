impl menu_label(title: str) -> str {
    shown = " ".join(title.split()) or "Untitled";
    shown = shown if len(shown) <= 48 else shown[:47] + "…";
    return shown.replace("&", "&&");
}

impl menus_for(recent: list[NoteInfo]) -> list[Menu] {
    recent_items = [Item(title=menu_label(n.title), told=f"recent:{n.id}") for n in recent];
    if not recent_items {
        recent_items = [Item(title="No Recent Notes", off=True)];
    }
    recent_items = recent_items + [
        Item(),
        Item(title="Clear Menu", told="clear-recent", off=not recent),
    ];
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
    views = [m for m in webwindow.standard_menus() if m.title.replace("&", "") == "View"];
    windows_menu = Menu(
        title="&Window", role="window", items=[Item(role="minimize"), Item(role="maximize")]
    );
    return [file, edit] + views + [windows_menu];
}
