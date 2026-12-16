import os;

def fresh(name: str) -> Store {
    return Store(folder=os.path.join(os.environ["NEOJAC_TEST_DIR"], name));
}

def outside(name: str, content: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    with open(path, "w") as f {
        f.write(content);
    }
    return path;
}

test "a new store has no shelves" {
    assert fresh("s").shelves() == [];
}

test "shelves are made, renamed and listed by name" {
    s = fresh("s");
    work = s.add_shelf("  Work ");
    s.add_shelf("Home");
    assert work.name == "Work";
    assert [x.name for x in s.shelves()] == ["Home", "Work"];
    renamed = s.rename_shelf(work.id, "Projects");
    assert renamed.name == "Projects";
    assert [x.name for x in s.shelves()] == ["Home", "Projects"];
}

test "a shelf needs a name" {
    s = fresh("s");
    try {
        s.add_shelf("   ");
        assert False, "an empty name was taken";
    } except ValueError {}
    home = s.add_shelf("Home");
    try {
        s.rename_shelf(home.id, "");
        assert False, "an empty rename was taken";
    } except ValueError {}
}

test "deleting a shelf deletes its notes" {
    s = fresh("s");
    home = s.add_shelf("Home");
    work = s.add_shelf("Work");
    gone = s.add_note(home.id, "milk", "and eggs");
    kept = s.add_note(work.id, "plan", "");
    s.delete_shelf(home.id);
    assert [x.name for x in s.shelves()] == ["Work"];
    assert s.note(gone.id) is None;
    assert s.note(kept.id) is not None;
}

test "notes are made, edited and deleted" {
    s = fresh("s");
    home = s.add_shelf("Home");
    n = s.add_note(home.id, "Shopping", "milk");
    assert n.changed > 0;
    edited = s.edit_note(n.id, "Shopping list", "milk, eggs");
    assert edited.title == "Shopping list" and edited.text == "milk, eggs";
    assert edited.changed >= n.changed;
    again = s.must_note(n.id);
    assert again.text == "milk, eggs";
    s.delete_note(n.id);
    assert s.note(n.id) is None;
    assert s.notes(home.id) == [];
}

test "an edit that changes nothing keeps the time" {
    s = fresh("s");
    home = s.add_shelf("Home");
    n = s.add_note(home.id, "a", "b");
    assert s.edit_note(n.id, "a", "b").changed == n.changed;
}

test "a shelf's notes come newest first, with a count" {
    s = fresh("s");
    home = s.add_shelf("Home");
    first = s.add_note(home.id, "first", "");
    second = s.add_note(home.id, "second", "");
    assert [x.id for x in s.notes(home.id)] == [second.id, first.id];
    s.edit_note(first.id, "first", "changed");
    assert [x.id for x in s.notes(home.id)] == [first.id, second.id];
    assert s.shelves()[0].count == 2;
}

test "a note moves to another shelf" {
    s = fresh("s");
    home = s.add_shelf("Home");
    work = s.add_shelf("Work");
    n = s.add_note(home.id, "plan", "");
    moved = s.move_note(n.id, work.id);
    assert moved.shelf_id == work.id;
    assert s.notes(home.id) == [];
    assert [x.id for x in s.notes(work.id)] == [n.id];
    try {
        s.move_note(n.id, 999);
        assert False, "moved to no shelf";
    } except KeyError {}
}

test "search finds every word in the title or the text" {
    s = fresh("s");
    home = s.add_shelf("Home");
    work = s.add_shelf("Work");
    milk = s.add_note(home.id, "Shopping", "Milk and eggs");
    plan = s.add_note(work.id, "Plan for milk delivery", "call the farm");
    s.add_note(work.id, "Other", "nothing here");
    assert {x.id for x in s.search("milk")} == {milk.id, plan.id};
    assert [x.id for x in s.search("MILK eggs")] == [milk.id];
    assert [x.id for x in s.search("farm delivery")] == [plan.id];
    assert s.search("   ") == [];
    assert s.search("zebra") == [];
}

test "search takes no pattern characters" {
    s = fresh("s");
    home = s.add_shelf("Home");
    s.add_note(home.id, "100% sure", "a_b");
    assert len(s.search("%")) == 1;
    assert len(s.search("_")) == 1;
    assert s.search("1_0") == [];
}

test "recent keeps the last five notes opened, newest first" {
    s = fresh("s");
    home = s.add_shelf("Home");
    ids = [s.add_note(home.id, f"n{i}", "").id for i in range(7)];
    for i in ids {
        s.opened(i);
    }
    s.opened(ids[3]);
    assert [x.id for x in s.recent()] == [ids[3], ids[6], ids[5], ids[4], ids[2]];
    s.delete_note(ids[6]);
    assert [x.id for x in s.recent()] == [ids[3], ids[5], ids[4], ids[2]];
}

test "everything is kept when the store is opened again" {
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "kept");
    s = Store(folder=folder);
    home = s.add_shelf("Home");
    n = s.add_note(home.id, "kept", "text");
    s.opened(n.id);
    again = Store(folder=folder);
    assert [x.name for x in again.shelves()] == ["Home"];
    assert again.must_note(n.id).text == "text";
    assert [x.id for x in again.recent()] == [n.id];
}

test "an attachment is a copy that outlives its original" {
    s = fresh("s");
    home = s.add_shelf("Home");
    n = s.add_note(home.id, "with files", "");
    original = outside("report.txt", "hello world");
    a = s.attach(n.id, original);
    assert a.name == "report.txt" and a.size == 11;
    os.remove(original);
    kept = s.attachment_path(a.id);
    with open(kept) as f {
        assert f.read() == "hello world";
    }
    assert [x.name for x in s.attachments(n.id)] == ["report.txt"];
}

test "two attachments of one name are both kept" {
    s = fresh("s");
    home = s.add_shelf("Home");
    n = s.add_note(home.id, "twice", "");
    first = s.attach(n.id, outside("a.txt", "one"));
    second = s.attach(n.id, outside("a.txt", "three"));
    assert s.attachment_path(first.id) != s.attachment_path(second.id);
    assert [x.size for x in s.attachments(n.id)] == [3, 5];
}

test "removing an attachment removes its copy" {
    s = fresh("s");
    home = s.add_shelf("Home");
    n = s.add_note(home.id, "files", "");
    a = s.attach(n.id, outside("x.bin", "xyz"));
    path = s.attachment_path(a.id);
    s.remove_attachment(a.id);
    assert not os.path.exists(path);
    assert s.attachments(n.id) == [];
}

test "deleting a note removes its attachments' copies" {
    s = fresh("s");
    home = s.add_shelf("Home");
    n = s.add_note(home.id, "files", "");
    path = s.attachment_path(s.attach(n.id, outside("y.txt", "y")).id);
    s.delete_shelf(home.id);
    assert not os.path.exists(path);
}

test "a folder is not attached" {
    s = fresh("s");
    home = s.add_shelf("Home");
    n = s.add_note(home.id, "files", "");
    try {
        s.attach(n.id, os.environ["NEOJAC_TEST_DIR"]);
        assert False, "a folder was attached";
    } except ValueError {}
    assert s.attachments(n.id) == [];
}

test "the recent list can be cleared" {
    s = fresh("s");
    home = s.add_shelf("Home");
    s.opened(s.add_note(home.id, "a", "").id);
    s.clear_recent();
    assert s.recent() == [];
}

test "a new note goes on the shelf asked for, else the first, else a new one" {
    s = fresh("s");
    made = s.shelf_for_new_note(0);
    assert [x.name for x in s.shelves()] == ["Notes"];
    assert made == s.shelves()[0].id;
    work = s.add_shelf("Work");
    assert s.shelf_for_new_note(work.id) == work.id;
    assert s.shelf_for_new_note(999) == made;
}

test "a deleted note's id is never given to a new one" {
    s = fresh("s");
    home = s.add_shelf("Home");
    gone = s.add_note(home.id, "gone", "");
    s.delete_note(gone.id);
    assert s.add_note(home.id, "new", "").id != gone.id;
}

test "several dropped paths are attached, and folders are left out by name" {
    s = fresh("s");
    home = s.add_shelf("Home");
    n = s.add_note(home.id, "drop", "");
    folder = os.path.join(os.environ["NEOJAC_TEST_DIR"], "photos");
    os.makedirs(folder);
    left_out = s.attach_all(n.id, [outside("a.txt", "a"), folder, outside("b.txt", "bb")]);
    assert left_out == ["photos"];
    assert [(x.name, x.size) for x in s.attachments(n.id)] == [("a.txt", 1), ("b.txt", 2)];
}
