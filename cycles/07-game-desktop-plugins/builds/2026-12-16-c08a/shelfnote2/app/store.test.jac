import os;
import tempfile;

def fresh -> Store {
    s = Store();
    s.open(tempfile.mkdtemp(prefix="shelfnote-test-"));
    return s;
}

test "a new store has no shelves, and first_shelf makes one" {
    s = fresh();
    assert s.shelves() == [];
    first = s.first_shelf();
    assert first.name == "Notes";
    assert [x.name for x in s.shelves()] == ["Notes"];
    assert s.first_shelf().id == first.id;
}

test "shelves are made, renamed and listed by name" {
    s = fresh();
    work = s.add_shelf("  Work   stuff ");
    home = s.add_shelf("home");
    assert work.name == "Work stuff";
    assert [x.name for x in s.shelves()] == ["home", "Work stuff"];
    renamed = s.rename_shelf(work.id, "Archive");
    assert renamed.id == work.id and renamed.name == "Archive";
    assert [x.name for x in s.shelves()] == ["Archive", "home"];
    assert home.count == 0;
}

test "a shelf needs a name" {
    s = fresh();
    for bad in ["", "   ", "x" * 81] {
        try {
            s.add_shelf(bad);
            assert False, f"{bad!r} was taken";
        } except ValueError {}
    }
    shelf = s.add_shelf("ok");
    try {
        s.rename_shelf(shelf.id, " ");
        assert False, "an empty rename was taken";
    } except ValueError {}
    assert s.shelf(shelf.id).name == "ok";
}

test "notes are made, edited and listed newest first" {
    s = fresh();
    shelf = s.add_shelf("Ideas");
    a = s.add_note(shelf.id, "First", "one");
    b = s.add_note(shelf.id, "Second", "two");
    assert a.title == "First" and a.text == "one" and a.shelf_id == shelf.id;
    assert a.changed > 0.0;
    assert [n.id for n in s.notes(shelf.id)] == [b.id, a.id];
    edited = s.edit_note(a.id, " First, again ", "one more");
    assert edited.title == "First, again" and edited.text == "one more";
    assert edited.changed >= a.changed;
    assert s.notes(shelf.id)[0].id == a.id;
    assert s.shelf(shelf.id).count == 2;
}

test "an edit that changes nothing keeps the time" {
    s = fresh();
    shelf = s.add_shelf("Ideas");
    a = s.add_note(shelf.id, "Same", "text");
    assert s.edit_note(a.id, "Same", "text").changed == a.changed;
}

test "notes are deleted" {
    s = fresh();
    shelf = s.add_shelf("Ideas");
    a = s.add_note(shelf.id, "Gone", "");
    s.delete_note(a.id);
    assert s.notes(shelf.id) == [];
    assert not s.has_note(a.id);
    try {
        s.note(a.id);
        assert False, "a deleted note was found";
    } except KeyError {}
}

test "a note moves to another shelf" {
    s = fresh();
    one = s.add_shelf("One");
    two = s.add_shelf("Two");
    n = s.add_note(one.id, "Travelling", "");
    moved = s.move_note(n.id, two.id);
    assert moved.shelf_id == two.id;
    assert s.notes(one.id) == [];
    assert [x.id for x in s.notes(two.id)] == [n.id];
    try {
        s.move_note(n.id, 9999);
        assert False, "moved to a shelf that is not there";
    } except KeyError {}
}

test "deleting a shelf deletes its notes" {
    s = fresh();
    one = s.add_shelf("One");
    two = s.add_shelf("Two");
    n = s.add_note(one.id, "In one", "");
    kept = s.add_note(two.id, "In two", "");
    s.delete_shelf(one.id);
    assert [x.name for x in s.shelves()] == ["Two"];
    assert not s.has_note(n.id);
    assert s.has_note(kept.id);
}

test "search finds every word in the title or the text, in any case" {
    s = fresh();
    one = s.add_shelf("One");
    two = s.add_shelf("Two");
    milk = s.add_note(one.id, "Shopping", "Milk and BREAD");
    bread = s.add_note(two.id, "Bread recipe", "flour, water");
    s.add_note(two.id, "Other", "nothing here");
    assert [n.id for n in s.search("bread")] == [bread.id, milk.id];
    assert [n.id for n in s.search("milk bread")] == [milk.id];
    assert [n.id for n in s.search("RECIPE water")] == [bread.id];
    assert s.search("absent") == [];
    assert s.search("   ") == [];
}

test "recent notes are the last five opened, newest first" {
    s = fresh();
    shelf = s.add_shelf("One");
    ids = [s.add_note(shelf.id, f"n{i}", "").id for i in range(7)];
    for id in ids {
        s.opened(id);
    }
    s.opened(ids[2]);
    assert [n.id for n in s.recent()] == [ids[2], ids[6], ids[5], ids[4], ids[3]];
    s.delete_note(ids[6]);
    assert [n.id for n in s.recent()] == [ids[2], ids[5], ids[4], ids[3]];
}

test "an attachment is a copy that outlives its original" {
    s = fresh();
    shelf = s.add_shelf("One");
    n = s.add_note(shelf.id, "With a file", "");
    outside = tempfile.mkdtemp(prefix="shelfnote-src-");
    original = os.path.join(outside, "report.txt");
    with open(original, "w") as f {
        f.write("hello attachment");
    }
    a = s.attach(n.id, original);
    os.remove(original);
    assert a.name == "report.txt" and a.size == 16 and a.note_id == n.id;
    kept = s.attachment_path(a.id);
    assert os.path.isfile(kept);
    with open(kept) as f {
        assert f.read() == "hello attachment";
    }
    assert [x.id for x in s.attachments(n.id)] == [a.id];
}

test "two attachments of one name are both kept" {
    s = fresh();
    shelf = s.add_shelf("One");
    n = s.add_note(shelf.id, "Twice", "");
    outside = tempfile.mkdtemp(prefix="shelfnote-src-");
    original = os.path.join(outside, "same.txt");
    with open(original, "w") as f {
        f.write("a");
    }
    first = s.attach(n.id, original);
    with open(original, "w") as f {
        f.write("bb");
    }
    second = s.attach(n.id, original);
    assert [a.size for a in s.attachments(n.id)] == [1, 2];
    assert s.attachment_path(first.id) != s.attachment_path(second.id);
}

test "a folder is not attached" {
    s = fresh();
    shelf = s.add_shelf("One");
    n = s.add_note(shelf.id, "Folder", "");
    try {
        s.attach(n.id, tempfile.mkdtemp());
        assert False, "a folder was attached";
    } except ValueError {}
    assert s.attachments(n.id) == [];
}

test "removing an attachment, or its note, removes its copy" {
    s = fresh();
    shelf = s.add_shelf("One");
    n = s.add_note(shelf.id, "Files", "");
    outside = tempfile.mkdtemp(prefix="shelfnote-src-");
    original = os.path.join(outside, "a.bin");
    with open(original, "wb") as f {
        f.write(b"\x00\x01");
    }
    a = s.attach(n.id, original);
    b = s.attach(n.id, original);
    a_path = s.attachment_path(a.id);
    b_path = s.attachment_path(b.id);
    s.detach(a.id);
    assert not os.path.exists(a_path);
    assert [x.id for x in s.attachments(n.id)] == [b.id];
    s.delete_note(n.id);
    assert not os.path.exists(b_path);
}

test "everything is still there after the store is opened again" {
    place = tempfile.mkdtemp(prefix="shelfnote-test-");
    s = Store();
    s.open(place);
    shelf = s.add_shelf("Kept");
    n = s.add_note(shelf.id, "Remember", "this");
    s.opened(n.id);
    s.set_setting("shelf", str(shelf.id));
    s.close();
    again = Store();
    again.open(place);
    assert [x.name for x in again.shelves()] == ["Kept"];
    assert again.note(n.id).text == "this";
    assert [x.id for x in again.recent()] == [n.id];
    assert again.setting("shelf") == str(shelf.id);
    assert again.setting("missing", "none") == "none";
}

test "a closed store says so" {
    s = Store();
    try {
        s.shelves();
        assert False, "a closed store answered";
    } except StoreClosed {}
}

test "the data directory can be chosen" {
    os.environ["SHELFNOTE_DATA"] = "/tmp/shelfnote-chosen";
    assert data_dir() == "/tmp/shelfnote-chosen";
    del os.environ["SHELFNOTE_DATA"];
    assert data_dir().lower().endswith("shelfnote");
}
