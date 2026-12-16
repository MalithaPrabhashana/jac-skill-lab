def note(id: int, title: str) -> Note {
    return Note(id=id, shelf_id=1, title=title, text="", changed=0.0);
}

def titles(items: list[Item]) -> list[str] {
    return [i.title for i in items];
}

test "the menu bar is File, Edit, View and Window" {
    bar = build_menus([]);
    assert [m.title.replace("&", "") for m in bar] == ["File", "Edit", "View", "Window"];
}

test "File has New Note, New Shelf, Open Recent and Close Window, with their keys" {
    file = build_menus([])[0];
    keys = {i.title.replace("&", ""): i.key for i in file.items if i.title};
    assert keys["New Note"] == "Mod+N";
    assert keys["New Shelf"] == "Mod+Shift+N";
    assert keys["Close Window"] == "Mod+W";
    assert "Open Recent" in keys;
    closing = [i for i in file.items if i.title.replace("&", "") == "Close Window"][0];
    assert closing.role == "close";
}

test "Edit keeps the platform's edits and has Find" {
    edit = build_menus([])[1];
    roles = [i.role for i in edit.items if i.role];
    assert roles == ["undo", "redo", "cut", "copy", "paste", "select-all"];
    find = [i for i in edit.items if i.told == "find"][0];
    assert find.key == "Mod+F" and find.title.replace("&", "") == "Find";
}

test "Open Recent lists the notes it is given, in order, and says when there are none" {
    empty = [i for i in build_menus([])[0].items if i.title == "Open &Recent"][0];
    assert titles(empty.items) == ["No Recent Notes"] and empty.items[0].off;
    recent = [note(3, "Third"), note(1, ""), note(2, "A & B")];
    shown = [i for i in build_menus(recent)[0].items if i.title == "Open &Recent"][0];
    assert titles(shown.items) == ["Third", "Untitled", "A && B"];
    assert [recent_told(i.told) for i in shown.items] == [3, 1, 2];
}

test "a long title is shortened in the menu" {
    label = recent_label(note(1, "x" * 100));
    assert len(label) == LABEL_LONGEST and label.endswith("…");
}

test "only a recent item's choice names a note" {
    assert recent_told("recent:12") == 12;
    assert recent_told("recent:") == 0;
    assert recent_told("recent:x") == 0;
    assert recent_told("find") == 0;
}

test "the signature changes with a title or the order" {
    a = recent_signature([note(1, "a"), note(2, "b")]);
    assert a == recent_signature([note(1, "a"), note(2, "b")]);
    assert a != recent_signature([note(2, "b"), note(1, "a")]);
    assert a != recent_signature([note(1, "A"), note(2, "b")]);
}

test "every menu can be given to a window" {
    for m in build_menus([note(1, "One"), note(2, "Two")]) {
        for i in m.items {
            assert not (i.role and i.told), f"{i.title} has a role and a choice";
        }
    }
}

test "no two items share a key" {
    seen: list[str] = [];
    def walk(items: list[Item]) {
        for i in items {
            if i.key {
                assert i.key not in seen, f"{i.key} is given twice";
                seen.append(i.key);
            }
            walk(i.items);
        }
    }
    for m in build_menus([note(1, "One")]) {
        walk(m.items);
    }
    assert "Mod+W" in seen and "Mod+F" in seen;
}
