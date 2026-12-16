import tempfile;
import from stdjac { RemoteRejected }

def ready -> str {
    books.open(tempfile.mkdtemp(prefix="shelfnote-svc-"));
    grant("http://127.0.0.1:1", "the-key");
    return "the-key";
}

test "a call without the windows' key is turned away" {
    ready();
    for wrong in ["", "the-kex", "the-key-and-more"] {
        try {
            list_shelves(wrong);
            assert False, f"{wrong!r} was let in";
        } except RemoteRejected {}
    }
}

test "a call with the key is answered" {
    k = ready();
    made = make_shelf(k, "Letters");
    assert [s.name for s in list_shelves(k)] == ["Letters"];
    assert chosen_shelf(k) == made.id;
}

test "a shelf with no name is refused with the reason" {
    k = ready();
    try {
        make_shelf(k, "  ");
        assert False, "an empty name was taken";
    } except RemoteRejected as e {
        assert "name" in str(e.detail);
    }
}

test "a new note with no shelf goes on the first shelf" {
    k = ready();
    n = make_note(k, 0);
    assert [s.name for s in list_shelves(k)] == ["Notes"];
    assert [x.id for x in shelf_notes(k, n.shelf_id)] == [n.id];
}

test "what is gone is refused, not failed" {
    k = ready();
    try {
        remove_note(k, 404);
        assert False, "a missing note was removed";
    } except RemoteRejected as e {
        assert "no longer" in str(e.detail);
    }
}

test "a note's attachments are listed and removed" {
    k = ready();
    n = make_note(k, 0);
    path = tempfile.mktemp(prefix="shelfnote-svc-file-");
    with open(path, "w") as f {
        f.write("data");
    }
    a = books.attach(n.id, path);
    assert [x.name for x in note_files(k, n.id)] == [a.name];
    remove_file(k, a.id);
    assert note_files(k, n.id) == [];
    try {
        remove_file(k, a.id);
        assert False, "a removed attachment was removed again";
    } except RemoteRejected {}
}

test "saving a note keeps its title and text" {
    k = ready();
    n = make_note(k, 0);
    saved = save_note(k, n.id, "Title", "Body");
    assert read_note(k, n.id).title == "Title" and saved.text == "Body";
    other = make_shelf(k, "Other");
    assert move_note(k, n.id, other.id).shelf_id == other.id;
}
