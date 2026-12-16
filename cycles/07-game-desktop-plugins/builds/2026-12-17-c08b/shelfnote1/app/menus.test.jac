def recent_notes(count: int) -> list[NoteInfo] {
    return [
        NoteInfo(id=i + 1, shelf_id=1, title=f"Note {i + 1}", snippet="", changed=0.0)
        for i in range(count)
    ];
}

def items_of(menus: list[Menu], title: str) -> list[Item] {
    return [m for m in menus if m.title.replace("&", "") == title][0].items;
}

def item_titled(items: list[Item], title: str) -> Item {
    return [i for i in items if i.title.replace("&", "") == title][0];
}

test "the menus are File, Edit, View and Window" {
    assert [m.title.replace("&", "") for m in menus_for([])] == ["File", "Edit", "View", "Window"];
}

test "File has New Note, New Shelf and Close Window on their keys" {
    file = items_of(menus_for([]), "File");
    new_note = item_titled(file, "New Note");
    assert new_note.key == "Mod+N" and new_note.told == "new-note";
    new_shelf = item_titled(file, "New Shelf");
    assert new_shelf.key == "Mod+Shift+N" and new_shelf.told == "new-shelf";
    close = item_titled(file, "Close Window");
    assert close.key == "Mod+W" and close.role == "close";
}

test "Mod+W closes from one item only" {
    keyed: list[str] = [];
    for m in menus_for([]) {
        for i in m.items {
            if i.key == "Mod+W" or i.role == "close" {
                keyed = keyed + [m.title];
            }
        }
    }
    assert len(keyed) == 1;
}

test "Edit has Find on Mod+F" {
    find = item_titled(items_of(menus_for([]), "Edit"), "Find");
    assert find.key == "Mod+F" and find.told == "find";
}

test "Open Recent lists the notes it is given, newest first" {
    opened = item_titled(items_of(menus_for(recent_notes(5)), "File"), "Open Recent");
    told = [i.told for i in opened.items if i.told.startswith("recent:")];
    assert told == ["recent:1", "recent:2", "recent:3", "recent:4", "recent:5"];
    assert opened.items[0].title == "Note 1";
    assert not item_titled(opened.items, "Clear Menu").off;
}

test "Open Recent with nothing opened says so" {
    opened = item_titled(items_of(menus_for([]), "File"), "Open Recent");
    assert opened.items[0].title == "No Recent Notes" and opened.items[0].off;
    assert item_titled(opened.items, "Clear Menu").off;
}

test "a recent note's title is shown plainly in the menu" {
    assert menu_label("") == "Untitled";
    assert menu_label("Fish & chips") == "Fish && chips";
    assert menu_label("a\nb") == "a b";
    assert len(menu_label("x" * 100)) == 48;
}
