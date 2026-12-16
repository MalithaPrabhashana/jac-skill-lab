import os;
import tempfile;

def with_note -> int {
    books.open(tempfile.mkdtemp(prefix="shelfnote-desk-"));
    return books.add_note(books.first_shelf().id, "Dropped on").id;
}

def file_of(name: str, content: str) -> str {
    path = os.path.join(tempfile.mkdtemp(prefix="shelfnote-drop-"), name);
    with open(path, "w") as f {
        f.write(content);
    }
    return path;
}

test "files dropped on a note are all attached" {
    id = with_note();
    refused = attach_all(id, [file_of("a.txt", "one"), file_of("b.md", "two!")]);
    assert refused == [];
    assert [(a.name, a.size) for a in books.attachments(id)] == [("a.txt", 3), ("b.md", 4)];
}

test "a folder or a missing path dropped with files is refused by name, and the files kept" {
    id = with_note();
    folder = tempfile.mkdtemp(prefix="shelfnote-folder-");
    refused = attach_all(id, [folder, file_of("kept.txt", "x"), "/no/such/file.txt"]);
    assert refused == [os.path.basename(folder), "file.txt"];
    assert [a.name for a in books.attachments(id)] == ["kept.txt"];
}

test "attachments are opened by the platform's own opener" {
    assert opener_for("darwin") == ["open"];
    assert opener_for("win32") == ["explorer"];
    assert opener_for("linux") == ["xdg-open"];
}

test "a window's title is its note's, or Untitled" {
    assert window_title("  Plans   for  May ") == "Plans for May";
    assert window_title("   ") == "Untitled";
}

test "each note's window has a name of its own, which keeps its place" {
    assert window_name(4) == "note-4";
    assert window_name(4) != window_name(5);
}

test "a page's address carries the windows' key" {
    grant("http://127.0.0.1:5000", "abc");
    assert page_url("/note/3") == "http://127.0.0.1:5000/note/3?k=abc";
    assert admits("abc") and not admits("abd") and not admits("");
}

test "a drop on a note's window attaches to that note, and a drop elsewhere to none" {
    id = with_note();
    w = Window(url="http://127.0.0.1:1/note", title="Dropped on");
    elsewhere = Window(url="http://127.0.0.1:1/", title="Shelfnote");
    note_windows[id] = w;
    note_dropped(w, [file_of("one.txt", "1"), file_of("two.txt", "22")]);
    note_dropped(elsewhere, [file_of("three.txt", "333")]);
    assert [a.name for a in books.attachments(id)] == ["one.txt", "two.txt"];
}
