"""The original SQLite store, kept as Python and called from Jac."""

import sqlite3
import threading
from collections import deque

_lock = threading.Lock()
_conn = sqlite3.connect(":memory:", check_same_thread=False)
_conn.executescript(
    """
    CREATE TABLE notes (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, title TEXT, body TEXT);
    CREATE TABLE links (from_id INTEGER, to_id INTEGER, PRIMARY KEY (from_id, to_id));
    """
)


def _q(sql, params=()):
    with _lock:
        rows = _conn.execute(sql, params).fetchall()
        _conn.commit()
        return rows


def _row(owner, note_id):
    if not str(note_id).isdigit():
        return None
    rows = _q("SELECT id, title, body FROM notes WHERE id = ? AND owner = ?", (int(note_id), owner))
    return rows[0] if rows else None


def _sorted(rows):
    return [{"id": str(r[0]), "title": r[1]} for r in sorted(rows, key=lambda r: r[1].lower())]


def add_note(owner, title, body):
    clean = title.strip()
    if not clean or _q("SELECT 1 FROM notes WHERE owner = ? AND lower(title) = lower(?)", (owner, clean)):
        return None
    with _lock:
        cur = _conn.execute(
            "INSERT INTO notes (owner, title, body) VALUES (?, ?, ?)", (owner, clean, body.strip())
        )
        _conn.commit()
    return {"id": str(cur.lastrowid), "title": clean}


def list_notes(owner):
    return _sorted(_q("SELECT id, title FROM notes WHERE owner = ?", (owner,)))


def get_note(owner, note_id):
    r = _row(owner, note_id)
    if r is None:
        return None
    out = _q("SELECT n.id, n.title FROM links l JOIN notes n ON n.id = l.to_id WHERE l.from_id = ?", (r[0],))
    back = _q("SELECT n.id, n.title FROM links l JOIN notes n ON n.id = l.from_id WHERE l.to_id = ?", (r[0],))
    return {"id": str(r[0]), "title": r[1], "body": r[2], "links_out": _sorted(out), "backlinks": _sorted(back)}


def delete_note(owner, note_id):
    r = _row(owner, note_id)
    if r is None:
        return False
    _q("DELETE FROM links WHERE from_id = ? OR to_id = ?", (r[0], r[0]))
    _q("DELETE FROM notes WHERE id = ?", (r[0],))
    return True


def link(owner, from_id, to_id):
    a, b = _row(owner, from_id), _row(owner, to_id)
    if a is None or b is None or a[0] == b[0]:
        return False
    if _q("SELECT 1 FROM links WHERE from_id = ? AND to_id = ?", (a[0], b[0])):
        return False
    _q("INSERT INTO links (from_id, to_id) VALUES (?, ?)", (a[0], b[0]))
    return True


def unlink(owner, from_id, to_id):
    a, b = _row(owner, from_id), _row(owner, to_id)
    if a is None or b is None or not _q("SELECT 1 FROM links WHERE from_id = ? AND to_id = ?", (a[0], b[0])):
        return False
    _q("DELETE FROM links WHERE from_id = ? AND to_id = ?", (a[0], b[0]))
    return True


def related(owner, note_id, depth):
    start = _row(owner, note_id)
    if start is None or depth < 1:
        return []
    dist = {start[0]: 0}
    queue = deque([start[0]])
    while queue:
        cur = queue.popleft()
        if dist[cur] >= depth:
            continue
        for (nxt,) in _q("SELECT to_id FROM links WHERE from_id = ?", (cur,)):
            if nxt not in dist:
                dist[nxt] = dist[cur] + 1
                queue.append(nxt)
    titles = [_q("SELECT title FROM notes WHERE id = ?", (i,))[0][0] for i in dist if i != start[0]]
    return sorted(titles, key=str.lower)
