test "a new library is empty and saves nothing until changed" {
    home = os.path.join(os.environ["NEOJAC_TEST_DIR"], "data");
    lib = open_library(home);
    assert lib.shelves == [] and lib.notes == [];
    assert not os.path.exists(os.path.join(home, "library.json"));
}

test "shelves are created, renamed and deleted" {
    lib = open_library(os.path.join(os.environ["NEOJAC_TEST_DIR"], "data"));
    work = lib.add_shelf("  Work  ");
    home_shelf = lib.add_shelf("");
    assert work.name == "Work";
    assert home_shelf.name == "New Shelf";
    assert lib.chosen == work.id;
    lib.rename_shelf(home_shelf.id, "Home");
    assert [s.name for s in lib.shelves] == ["Work", "Home"];
    lib.rename_shelf(home_shelf.id, "   ");
    assert lib.shelf(home_shelf.id).name == "Home";
    lib.delete_shelf(work.id);
    assert [s.name for s in lib.shelves] == ["Home"];
    assert lib.chosen == home_shelf.id;
    try {
        lib.rename_shelf("s99", "x");
        assert False, "renamed a shelf that is not there";
    } except KeyError {}
}

test "deleting a shelf deletes its notes" {
    lib = open_library(os.path.join(os.environ["NEOJAC_TEST_DIR"], "data"));
    a = lib.add_shelf("A");
    b = lib.add_shelf("B");
    lib.add_note(a.id, "one");
    kept = lib.add_note(b.id, "two");
    lib.delete_shelf(a.id);
    assert [n.id for n in lib.notes] == [kept.id];
}

test "notes are created, edited and deleted" {
    lib = open_library(os.path.join(os.environ["NEOJAC_TEST_DIR"], "data"));
    s = lib.add_shelf("Ideas");
    n = lib.add_note(s.id, "Groceries", "milk");
    assert n.title == "Groceries" and n.text == "milk" and n.changed > 0.0;
    before = n.changed;
    time.sleep(0.01);
    lib.edit_note(n.id, "Shopping", "milk, eggs");
    got = lib.note(n.id);
    assert got.title == "Shopping" and got.text == "milk, eggs";
    assert got.changed > before;
    lib.delete_note(n.id);
    assert lib.note(n.id) is None;
    try {
        lib.add_note("s99", "x");
        assert False, "added a note to a shelf that is not there";
    } except KeyError {}
}

test "an edit that changes nothing keeps the time" {
    lib = open_library(os.path.join(os.environ["NEOJAC_TEST_DIR"], "data"));
    s = lib.add_shelf("Ideas");
    n = lib.add_note(s.id, "Same", "text");
    before = n.changed;
    time.sleep(0.01);
    lib.edit_note(n.id, "Same", "text");
    assert lib.note(n.id).changed == before;
}

test "notes of a shelf come newest first" {
    lib = open_library(os.path.join(os.environ["NEOJAC_TEST_DIR"], "data"));
    s = lib.add_shelf("Ideas");
    other = lib.add_shelf("Other");
    first = lib.add_note(s.id, "first");
    time.sleep(0.01);
    second = lib.add_note(s.id, "second");
    lib.add_note(other.id, "elsewhere");
    assert [n.id for n in lib.notes_on(s.id)] == [second.id, first.id];
    time.sleep(0.01);
    lib.edit_note(first.id, "first", "changed");
    assert [n.id for n in lib.notes_on(s.id)] == [first.id, second.id];
    assert [c.count for c in lib.counted()] == [2, 1];
}

test "a note moves to another shelf" {
    lib = open_library(os.path.join(os.environ["NEOJAC_TEST_DIR"], "data"));
    a = lib.add_shelf("A");
    b = lib.add_shelf("B");
    n = lib.add_note(a.id, "wanderer");
    lib.move_note(n.id, b.id);
    assert lib.notes_on(a.id) == [];
    assert [x.id for x in lib.notes_on(b.id)] == [n.id];
    try {
        lib.move_note(n.id, "s99");
        assert False, "moved a note to a shelf that is not there";
    } except KeyError {}
}

test "search finds every word in the title or the text, in any case" {
    lib = open_library(os.path.join(os.environ["NEOJAC_TEST_DIR"], "data"));
    a = lib.add_shelf("A");
    b = lib.add_shelf("B");
    milk = lib.add_note(a.id, "Groceries", "Milk and eggs");
    trip = lib.add_note(b.id, "Trip to Kandy", "pack the camera");
    assert [n.id for n in lib.search("milk")] == [milk.id];
    assert [n.id for n in lib.search("KANDY camera")] == [trip.id];
    assert lib.search("milk camera") == [];
    assert lib.search("   ") == [];
    assert len(lib.search("e")) == 2;
}

test "everything is there after the library is opened again" {
    home = os.path.join(os.environ["NEOJAC_TEST_DIR"], "data");
    lib = open_library(home);
    s = lib.add_shelf("Kept");
    n = lib.add_note(s.id, "Stays", "across launches");
    lib.opened(n.id);
    again = open_library(home);
    assert [x.name for x in again.shelves] == ["Kept"];
    got = again.note(n.id);
    assert got.title == "Stays" and got.text == "across launches";
    assert got.changed == n.changed;
    assert again.recent == [n.id];
    assert again.chosen == s.id;
    made = again.add_shelf("Next");
    assert made.id != s.id and made.id != n.id;
}

test "recent keeps the last five notes opened, newest first" {
    lib = open_library(os.path.join(os.environ["NEOJAC_TEST_DIR"], "data"));
    s = lib.add_shelf("A");
    ids = [lib.add_note(s.id, f"note {i}").id for i in range(7)];
    for i in ids {
        lib.opened(i);
    }
    lib.opened(ids[2]);
    assert lib.recent == [ids[2], ids[6], ids[5], ids[4], ids[3]];
    lib.delete_note(ids[6]);
    assert [n.id for n in lib.recent_notes()] == [ids[2], ids[5], ids[4], ids[3]];
}

test "an attachment is a copy that outlives its original" {
    base = os.environ["NEOJAC_TEST_DIR"];
    home = os.path.join(base, "data");
    original = os.path.join(base, "photo.txt");
    with open(original, "w") as f {
        f.write("hello attachment");
    }
    lib = open_library(home);
    s = lib.add_shelf("A");
    n = lib.add_note(s.id, "with a file");
    a = lib.attach(n.id, original);
    assert a.name == "photo.txt" and a.size == 16;
    os.remove(original);
    kept = lib.attachment_path(n.id, a.id);
    with open(kept) as f {
        assert f.read() == "hello attachment";
    }
    again = open_library(home);
    assert [x.name for x in again.note(n.id).attachments] == ["photo.txt"];
    again.detach(n.id, a.id);
    assert again.note(n.id).attachments == [];
    assert not os.path.exists(kept);
}

test "a folder is not attached" {
    base = os.environ["NEOJAC_TEST_DIR"];
    lib = open_library(os.path.join(base, "data"));
    s = lib.add_shelf("A");
    n = lib.add_note(s.id, "x");
    try {
        lib.attach(n.id, base);
        assert False, "attached a folder";
    } except ValueError {}
}

test "deleting a note removes its attachments" {
    base = os.environ["NEOJAC_TEST_DIR"];
    original = os.path.join(base, "doc.txt");
    with open(original, "w") as f {
        f.write("x");
    }
    lib = open_library(os.path.join(base, "data"));
    s = lib.add_shelf("A");
    n = lib.add_note(s.id, "x");
    a = lib.attach(n.id, original);
    kept = lib.attachment_path(n.id, a.id);
    lib.delete_note(n.id);
    assert not os.path.exists(kept);
}

test "a new note goes beside the note in front, else on the chosen shelf" {
    lib = open_library(os.path.join(os.environ["NEOJAC_TEST_DIR"], "data"));
    made = lib.shelf_for_new();
    assert made.name == "Notes" and lib.shelves == [made];
    other = lib.add_shelf("Other");
    n = lib.add_note(other.id, "x");
    assert lib.shelf_for_new().id == made.id;
    assert lib.shelf_for_new(n.id).id == other.id;
    lib.choose(other.id);
    assert lib.shelf_for_new("n999").id == other.id;
}
