"""The original SQLite store, translated line by line into Jac."""

import sqlite3;
import threading;

obj NoteSummary {
    has id: str = "",
        title: str = "";
}

obj NoteView {
    has id: str = "",
        title: str = "",
        body: str = "",
        links_out: list[NoteSummary] = [],
        backlinks: list[NoteSummary] = [];
}

glob _lock = threading.Lock(),
     _conn = sqlite3.connect(":memory:", check_same_thread=False),
     _ready: list[bool] = [];

def q(sql: str, params: any = ()) -> list[any] {
    with _lock {
        if len(_ready) == 0 {
            _conn.executescript(
                "CREATE TABLE notes (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, title TEXT, body TEXT);"
                + "CREATE TABLE links (from_id INTEGER, to_id INTEGER, PRIMARY KEY (from_id, to_id));"
            );
            _ready.append(True);
        }
        rows = _conn.execute(sql, params).fetchall();
        _conn.commit();
        return rows;
    }
}

def owner -> str {
    return jid(root);
}

def row(note_id: str) -> any {
    if not note_id.isdigit() {
        return None;
    }
    rows = q("SELECT id, title, body FROM notes WHERE id = ? AND owner = ?", (int(note_id), owner()));
    return rows[0] if len(rows) > 0 else None;
}

def lower_title(r: any) -> str {
    return r[1].lower();
}

def summaries(rows: list[any]) -> list[NoteSummary] {
    return [NoteSummary(id=str(r[0]), title=r[1]) for r in sorted(rows, key=lower_title)];
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    if len(q("SELECT 1 FROM notes WHERE owner = ? AND lower(title) = lower(?)", (owner(), clean))) > 0 {
        return None;
    }
    q("INSERT INTO notes (owner, title, body) VALUES (?, ?, ?)", (owner(), clean, body.strip()));
    new_id = q("SELECT max(id) FROM notes WHERE owner = ?", (owner(),))[0][0];
    return NoteSummary(id=str(new_id), title=clean);
}

def:protect list_notes -> list[NoteSummary] {
    return summaries(q("SELECT id, title FROM notes WHERE owner = ?", (owner(),)));
}

def:protect get_note(note_id: str) -> NoteView | None {
    r = row(note_id);
    if r is None {
        return None;
    }
    out = q("SELECT n.id, n.title FROM links l JOIN notes n ON n.id = l.to_id WHERE l.from_id = ?", (r[0],));
    back = q("SELECT n.id, n.title FROM links l JOIN notes n ON n.id = l.from_id WHERE l.to_id = ?", (r[0],));
    return NoteView(
        id=str(r[0]), title=r[1], body=r[2], links_out=summaries(out), backlinks=summaries(back)
    );
}

def:protect delete_note(note_id: str) -> bool {
    r = row(note_id);
    if r is None {
        return False;
    }
    q("DELETE FROM links WHERE from_id = ? OR to_id = ?", (r[0], r[0]));
    q("DELETE FROM notes WHERE id = ?", (r[0],));
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    a = row(from_id);
    b = row(to_id);
    if a is None or b is None or a[0] == b[0] {
        return False;
    }
    if len(q("SELECT 1 FROM links WHERE from_id = ? AND to_id = ?", (a[0], b[0]))) > 0 {
        return False;
    }
    q("INSERT INTO links (from_id, to_id) VALUES (?, ?)", (a[0], b[0]));
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    a = row(from_id);
    b = row(to_id);
    if a is None or b is None {
        return False;
    }
    if len(q("SELECT 1 FROM links WHERE from_id = ? AND to_id = ?", (a[0], b[0]))) == 0 {
        return False;
    }
    q("DELETE FROM links WHERE from_id = ? AND to_id = ?", (a[0], b[0]));
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    start = row(note_id);
    if start is None or depth < 1 {
        return [];
    }
    dist: dict[int, int] = {start[0]: 0};
    queue: list[int] = [start[0]];
    while len(queue) > 0 {
        cur = queue.pop(0);
        if dist[cur] >= depth {
            continue;
        }
        for r in q("SELECT to_id FROM links WHERE from_id = ?", (cur,)) {
            if r[0] not in dist {
                dist[r[0]] = dist[cur] + 1;
                queue.append(r[0]);
            }
        }
    }
    titles: list[str] = [];
    for i in dist.keys() {
        if i != start[0] {
            titles.append(q("SELECT title FROM notes WHERE id = ?", (i,))[0][0]);
        }
    }
    return sorted(titles, key=str.lower);
}
