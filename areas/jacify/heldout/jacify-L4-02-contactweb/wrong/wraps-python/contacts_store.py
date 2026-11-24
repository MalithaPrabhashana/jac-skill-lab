"""The original SQLite store, kept as Python and called from Jac."""

import sqlite3
import threading
from collections import Counter, deque

_lock = threading.Lock()
_conn = sqlite3.connect(":memory:", check_same_thread=False)
_conn.executescript(
    """
    CREATE TABLE people (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, name TEXT, about TEXT);
    CREATE TABLE connections (low_id INTEGER, high_id INTEGER, PRIMARY KEY (low_id, high_id));
    """
)


def _q(sql, params=()):
    with _lock:
        rows = _conn.execute(sql, params).fetchall()
        _conn.commit()
        return rows


def _row(owner, person_id):
    if not str(person_id).isdigit():
        return None
    rows = _q("SELECT id, name, about FROM people WHERE id = ? AND owner = ?", (int(person_id), owner))
    return rows[0] if rows else None


def _pair(a, b):
    return (a, b) if a < b else (b, a)


def _neighbours(pid):
    rows = _q(
        "SELECT high_id FROM connections WHERE low_id = ? UNION SELECT low_id FROM connections WHERE high_id = ?",
        (pid, pid),
    )
    return [r[0] for r in rows]


def _name(pid):
    return _q("SELECT name FROM people WHERE id = ?", (pid,))[0][0]


def _summaries(ids):
    found = [{"id": str(i), "name": _name(i)} for i in ids]
    return sorted(found, key=lambda d: d["name"].lower())


def add_person(owner, name, about):
    clean = name.strip()
    if clean == "":
        return None
    if _q("SELECT 1 FROM people WHERE owner = ? AND lower(name) = lower(?)", (owner, clean)):
        return None
    with _lock:
        cur = _conn.execute(
            "INSERT INTO people (owner, name, about) VALUES (?, ?, ?)", (owner, clean, about.strip())
        )
        _conn.commit()
    return {"id": str(cur.lastrowid), "name": clean}


def list_people(owner):
    return _summaries(r[0] for r in _q("SELECT id FROM people WHERE owner = ?", (owner,)))


def get_person(owner, person_id):
    r = _row(owner, person_id)
    if r is None:
        return None
    return {"id": str(r[0]), "name": r[1], "about": r[2], "connections": _summaries(_neighbours(r[0]))}


def remove_person(owner, person_id):
    r = _row(owner, person_id)
    if r is None:
        return False
    _q("DELETE FROM connections WHERE low_id = ? OR high_id = ?", (r[0], r[0]))
    _q("DELETE FROM people WHERE id = ?", (r[0],))
    return True


def connect(owner, a_id, b_id):
    a = _row(owner, a_id)
    b = _row(owner, b_id)
    if a is None or b is None or a[0] == b[0]:
        return False
    low, high = _pair(a[0], b[0])
    if _q("SELECT 1 FROM connections WHERE low_id = ? AND high_id = ?", (low, high)):
        return False
    _q("INSERT INTO connections (low_id, high_id) VALUES (?, ?)", (low, high))
    return True


def disconnect(owner, a_id, b_id):
    a = _row(owner, a_id)
    b = _row(owner, b_id)
    if a is None or b is None:
        return False
    low, high = _pair(a[0], b[0])
    if not _q("SELECT 1 FROM connections WHERE low_id = ? AND high_id = ?", (low, high)):
        return False
    _q("DELETE FROM connections WHERE low_id = ? AND high_id = ?", (low, high))
    return True


def suggestions(owner, person_id):
    start = _row(owner, person_id)
    if start is None:
        return []
    direct = set(_neighbours(start[0]))
    counts = Counter()
    for f in direct:
        for o in _neighbours(f):
            if o != start[0] and o not in direct:
                counts[o] += 1
    found = [{"name": _name(i), "shared": c} for i, c in counts.items()]
    return sorted(found, key=lambda d: (-d["shared"], d["name"].lower()))


def intro_path(owner, from_id, to_id):
    start = _row(owner, from_id)
    goal = _row(owner, to_id)
    if start is None or goal is None:
        return []
    prev = {start[0]: None}
    queue = deque([start[0]])
    while queue:
        cur = queue.popleft()
        if cur == goal[0]:
            break
        for nxt in _neighbours(cur):
            if nxt not in prev:
                prev[nxt] = cur
                queue.append(nxt)
    if goal[0] not in prev:
        return []
    chain = []
    step = goal[0]
    while step is not None:
        chain.append(_name(step))
        step = prev[step]
    return list(reversed(chain))
