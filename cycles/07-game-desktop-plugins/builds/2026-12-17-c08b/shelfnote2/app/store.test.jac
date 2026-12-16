def fresh -> Store {
    return open_store(os.path.join(os.environ["NEOJAC_TEST_DIR"], "data"));
}

def raises_value(does: Callable[[], None]) -> str {
    try {
        does();
    } except ValueError as e {
        return str(e);
    }
    return "";
}

test "a new store has no shelves" {
    assert fresh().shelves() == [];
}

test "shelves are made, listed by name and counted" {
    s = fresh();
    work = s.add_shelf("  Work   things ");
    home = s.add_shelf("home");
    s.add_note(work.id, "a", "b");
    s.add_note(work.id, "c", "d");
    names = [(x.name, x.count) for x in s.shelves()];
    assert names == [("home", 0), ("Work things", 2)], str(names);
    assert work.name == "Work things";
    assert s.shelf(home.id) is not None;
    assert s.shelf(9999) is None;
}

test "a shelf needs a name of its own" {
    s = fresh();
    s.add_shelf("Ideas");
    assert raises_value(lambda { s.add_shelf("   "); }) != "";
    assert "already" in raises_value(lambda { s.add_shelf("ideas"); });
}

test "a shelf is renamed" {
    s = fresh();
    a = s.add_shelf("A");
    b = s.add_shelf("B");
    assert s.rename_shelf(a.id, "Alpha").name == "Alpha";
    assert s.rename_shelf(a.id, "alpha").name == "alpha";
    assert "already" in raises_value(lambda { s.rename_shelf(b.id, "ALPHA"); });
    assert [x.name for x in s.shelves()] == ["alpha", "B"];
}

test "deleting a shelf deletes its notes and no others" {
    s = fresh();
    a = s.add_shelf("A");
    b = s.add_shelf("B");
    gone = s.add_note(a.id, "gone", "");
    kept = s.add_note(b.id, "kept", "");
    s.delete_shelf(a.id);
    assert [x.name for x in s.shelves()] == ["B"];
    assert s.note(gone.id) is None;
    assert s.note(kept.id) is not None;
    try {
        s.delete_shelf(a.id);
        assert False, "deleted twice";
    } except KeyError {}
}

test "a note keeps its title, text and the time it changed" {
    s = fresh();
    a = s.add_shelf("A");
    before = time.time();
    n = s.add_note(a.id, "Milk", "two litres");
    got = s.note(n.id);
    assert got is not None;
    assert got.title == "Milk" and got.text == "two litres" and got.shelf_id == a.id;
    assert got.changed >= before - 1;
}

test "editing a note changes its text and its time" {
    s = fresh();
    a = s.add_shelf("A");
    n = s.add_note(a.id, "t", "x");
    time.sleep(0.02);
    e = s.edit_note(n.id, "t2", "y");
    got = s.note(n.id);
    assert got is not None and got.title == "t2" and got.text == "y";
    assert e.changed > n.changed;
    same = s.edit_note(n.id, "t2", "y");
    assert same.changed == e.changed;
}

test "notes are listed most lately changed first" {
    s = fresh();
    a = s.add_shelf("A");
    first = s.add_note(a.id, "first", "");
    time.sleep(0.02);
    second = s.add_note(a.id, "second", "");
    assert [n.title for n in s.notes(a.id)] == ["second", "first"];
    time.sleep(0.02);
    s.edit_note(first.id, "first", "changed");
    assert [n.id for n in s.notes(a.id)] == [first.id, second.id];
}

test "a note is deleted" {
    s = fresh();
    a = s.add_shelf("A");
    n = s.add_note(a.id);
    s.delete_note(n.id);
    assert s.note(n.id) is None;
    assert s.notes(a.id) == [];
}

test "a note is moved to another shelf" {
    s = fresh();
    a = s.add_shelf("A");
    b = s.add_shelf("B");
    n = s.add_note(a.id, "go", "");
    moved = s.move_note(n.id, b.id);
    assert moved.shelf_id == b.id;
    assert s.notes(a.id) == [];
    assert [x.id for x in s.notes(b.id)] == [n.id];
    try {
        s.move_note(n.id, 9999);
        assert False, "moved nowhere";
    } except KeyError {}
}

test "a note needs a shelf" {
    s = fresh();
    try {
        s.add_note(42, "x", "");
        assert False, "added to no shelf";
    } except KeyError {}
}

test "search finds every word in a title or a text, in any case, on every shelf" {
    s = fresh();
    a = s.add_shelf("A");
    b = s.add_shelf("B");
    milk = s.add_note(a.id, "Shopping", "Milk and bread");
    plan = s.add_note(b.id, "Milk plan", "for the week");
    s.add_note(b.id, "Other", "nothing here");
    assert {n.id for n in s.search("milk")} == {milk.id, plan.id};
    assert [n.id for n in s.search("MILK bread")] == [milk.id];
    assert [n.id for n in s.search("plan week")] == [plan.id];
    assert s.search("cheese") == [];
    assert s.search("   ") == [];
}

test "the five notes opened last are recent, newest first" {
    s = fresh();
    a = s.add_shelf("A");
    ids = [s.add_note(a.id, f"n{i}", "").id for i in range(7)];
    for i in ids {
        s.opened(i);
    }
    s.opened(ids[2]);
    got = [n.id for n in s.recent()];
    assert got == [ids[2], ids[6], ids[5], ids[4], ids[3]], str(got);
    s.delete_note(ids[6]);
    assert [n.id for n in s.recent()] == [ids[2], ids[5], ids[4], ids[3]];
}

test "everything is kept when the store is opened again" {
    home = os.path.join(os.environ["NEOJAC_TEST_DIR"], "kept");
    s = open_store(home);
    a = s.add_shelf("Kept");
    n = s.add_note(a.id, "title", "text");
    s.opened(n.id);
    s.close();
    again = open_store(home);
    assert [x.name for x in again.shelves()] == ["Kept"];
    got = again.note(n.id);
    assert got is not None and got.text == "text";
    assert [x.id for x in again.recent()] == [n.id];
}

test "an attachment is a copy, kept after the original is gone" {
    s = fresh();
    a = s.add_shelf("A");
    n = s.add_note(a.id, "with file", "");
    source = os.path.join(os.environ["NEOJAC_TEST_DIR"], "report.txt");
    with open(source, "w") as f {
        f.write("hello attachments");
    }
    att = s.attach(n.id, source);
    os.remove(source);
    assert att.name == "report.txt" and att.size == 17;
    listed = s.attachments(n.id);
    assert [x.name for x in listed] == ["report.txt"];
    with open(listed[0].path) as f {
        assert f.read() == "hello attachments";
    }
}

test "an attachment is removed with its file" {
    s = fresh();
    a = s.add_shelf("A");
    n = s.add_note(a.id);
    source = os.path.join(os.environ["NEOJAC_TEST_DIR"], "x.bin");
    with open(source, "wb") as f {
        f.write(b"\x00\x01\x02");
    }
    first = s.attach(n.id, source);
    second = s.attach(n.id, source);
    assert first.path != second.path;
    s.detach(first.id);
    assert not os.path.exists(first.path);
    assert [x.id for x in s.attachments(n.id)] == [second.id];
    assert s.attachment(first.id) is None;
}

test "deleting a note deletes its attachments" {
    s = fresh();
    a = s.add_shelf("A");
    n = s.add_note(a.id);
    source = os.path.join(os.environ["NEOJAC_TEST_DIR"], "y.txt");
    with open(source, "w") as f {
        f.write("y");
    }
    att = s.attach(n.id, source);
    s.delete_note(n.id);
    assert not os.path.exists(att.path);
}

test "a folder is not attached" {
    s = fresh();
    a = s.add_shelf("A");
    n = s.add_note(a.id);
    assert raises_value(lambda { s.attach(n.id, os.environ["NEOJAC_TEST_DIR"]); }) != "";
    assert s.attachments(n.id) == [];
}

test "the data directory is the one the environment names" {
    os.environ["JAC_SHELFNOTE_DATA"] = "/somewhere/else";
    assert default_home() == "/somewhere/else";
}

test "dropped files are attached and folders are refused by name" {
    s = fresh();
    a = s.add_shelf("A");
    n = s.add_note(a.id);
    dir = os.environ["NEOJAC_TEST_DIR"];
    one = os.path.join(dir, "one.txt");
    two = os.path.join(dir, "two.md");
    folder = os.path.join(dir, "pics");
    os.makedirs(folder);
    for path in [one, two] {
        with open(path, "w") as f {
            f.write("text");
        }
    }
    refused = s.attach_paths(n.id, [one, folder + "/", two, os.path.join(dir, "missing.pdf")]);
    assert refused == ["pics", "missing.pdf"], str(refused);
    assert [x.name for x in s.attachments(n.id)] == ["one.txt", "two.md"];
    assert drop_problem([]) == "";
    assert "“pics”" in drop_problem(refused);
}

test "a dropped file is not attached to a deleted note" {
    s = fresh();
    a = s.add_shelf("A");
    n = s.add_note(a.id);
    s.delete_note(n.id);
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "late.txt");
    with open(path, "w") as f {
        f.write("late");
    }
    try {
        s.attach_paths(n.id, [path]);
        assert False, "attached to a deleted note";
    } except KeyError {}
}
