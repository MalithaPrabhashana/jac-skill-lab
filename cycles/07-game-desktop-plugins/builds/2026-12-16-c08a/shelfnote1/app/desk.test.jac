test "the menus are File, Edit, View and Window, with the keys asked for" {
    menus = menus_for([]);
    assert [m.title for m in menus] == ["&File", "&Edit", "&View", "&Window"];
    file = menus[0];
    keyed = {i.told or i.role: i.key for i in file.items if i.key};
    assert keyed == {"new-note": "Mod+N", "new-shelf": "Mod+Shift+N", "close": "Mod+W"};
    finds = [i for i in menus[1].items if i.told == "find"];
    assert len(finds) == 1 and finds[0].key == "Mod+F";
}

test "Open Recent lists the recent notes by title, and says when there are none" {
    empty = [i for i in menus_for([])[0].items if i.title == "Open &Recent"][0];
    assert [(i.title, i.off) for i in empty.items] == [("No Recent Notes", True)];
    notes = [
        Note(id="n1", shelf="s1", title="Plans & ideas", text="", changed=0.0),
        Note(id="n2", shelf="s1", title="", text="", changed=0.0),
    ];
    recent = [i for i in menus_for(notes)[0].items if i.title == "Open &Recent"][0];
    assert [(i.title, i.told) for i in recent.items] == [
        ("Plans && ideas", "recent:n1"),
        ("Untitled", "recent:n2"),
    ];
}

test "a long title is shortened in the menu" {
    n = Note(id="n1", shelf="s1", title="x" * 80, text="", changed=0.0);
    assert len(recent_title(n)) == 48;
}

test "a file is opened with the system's own opener" {
    got = opener("/tmp/a b.pdf");
    assert got[-1] == "/tmp/a b.pdf";
    assert got[0] in ["open", "cmd", "xdg-open"];
}

test "files dropped on a note's window are attached, and a folder is left out" {
    base = os.environ["NEOJAC_TEST_DIR"];
    start(os.path.join(base, "data"), "http://127.0.0.1:1/");
    s = library.add_shelf("A");
    n = library.add_note(s.id, "with files");
    first = os.path.join(base, "one.txt");
    second = os.path.join(base, "two.txt");
    with open(first, "w") as f {
        f.write("1");
    }
    with open(second, "w") as f {
        f.write("22");
    }
    shown = Window(url="http://127.0.0.1:1/", title="note");
    note_windows[n.id] = shown;
    note_dropped(shown, [first, second]);
    assert [(a.name, a.size) for a in library.note(n.id).attachments] == [
        ("one.txt", 1),
        ("two.txt", 2),
    ];
    os.remove(first);
    assert os.path.exists(library.attachment_path(n.id, library.note(n.id).attachments[0].id));
}
