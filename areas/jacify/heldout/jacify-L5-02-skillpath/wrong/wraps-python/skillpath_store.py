"""The original data layer, kept as Python on SQLite and called from Jac."""

import sqlite3
import threading

_lock = threading.Lock()
_conn = sqlite3.connect(":memory:", check_same_thread=False)
_conn.executescript(
    """
    CREATE TABLE topics (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, name TEXT, summary TEXT, hours INTEGER, learned INTEGER DEFAULT 0);
    CREATE TABLE prerequisites (topic_id INTEGER, requires_id INTEGER, PRIMARY KEY (topic_id, requires_id));
    CREATE TABLE topic_tags (topic_id INTEGER, tag TEXT, PRIMARY KEY (topic_id, tag));
    CREATE TABLE resources (id INTEGER PRIMARY KEY AUTOINCREMENT, topic_id INTEGER, title TEXT, url TEXT);
    """
)


def _q(sql, params=()):
    with _lock:
        cur = _conn.execute(sql, params)
        rows = cur.fetchall()
        _conn.commit()
        return rows, cur.lastrowid


def q(sql, params=()):
    return _q(sql, params)[0]


def _row(owner, topic_id):
    if not str(topic_id).isdigit():
        return None
    rows = q("SELECT id, name, summary, hours, learned FROM topics WHERE id = ? AND owner = ?", (int(topic_id), owner))
    return rows[0] if rows else None


def _summaries(rows):
    return [{"id": str(r[0]), "name": r[1], "learned": bool(r[2])} for r in sorted(rows, key=lambda r: r[1].lower())]


def _needs(tid):
    return [r[0] for r in q("SELECT requires_id FROM prerequisites WHERE topic_id = ?", (tid,))]


def _needed(start, depth):
    found, frontier, step = [], [start], 0
    while frontier and step < depth:
        nxt = []
        for t in frontier:
            for r in _needs(t):
                if r != start and r not in found:
                    found.append(r)
                    nxt.append(r)
        frontier, step = nxt, step + 1
    return found


def _many(ids):
    if not ids:
        return []
    marks = ",".join("?" for _ in ids)
    return q(f"SELECT id, name, learned FROM topics WHERE id IN ({marks})", tuple(ids))


def add_topic(owner, name, summary, hours, tags):
    clean = name.strip()
    if not clean or hours < 0:
        return None
    if q("SELECT 1 FROM topics WHERE owner = ? AND lower(name) = ?", (owner, clean.lower())):
        return None
    _, tid = _q("INSERT INTO topics (owner, name, summary, hours) VALUES (?, ?, ?, ?)", (owner, clean, summary.strip(), hours))
    for raw in tags:
        tag = raw.strip().lower()
        if tag:
            q("INSERT OR IGNORE INTO topic_tags (topic_id, tag) VALUES (?, ?)", (tid, tag))
    return {"id": str(tid), "name": clean, "learned": False}


def list_topics(owner):
    return _summaries(q("SELECT id, name, learned FROM topics WHERE owner = ?", (owner,)))


def topic_row(owner, topic_id):
    r = _row(owner, topic_id)
    return None if r is None else {"name": r[1], "summary": r[2], "hours": r[3]}


def get_topic(owner, topic_id):
    r = _row(owner, topic_id)
    if r is None:
        return None
    tid = r[0]
    unlocks = [x[0] for x in q("SELECT topic_id FROM prerequisites WHERE requires_id = ?", (tid,))]
    return {
        "id": str(tid), "name": r[1], "summary": r[2], "hours": r[3], "learned": bool(r[4]),
        "tags": sorted(x[0] for x in q("SELECT tag FROM topic_tags WHERE topic_id = ?", (tid,))),
        "requires": _summaries(_many(_needs(tid))),
        "unlocks": _summaries(_many(unlocks)),
        "resources": [{"title": x[0], "url": x[1]} for x in q("SELECT title, url FROM resources WHERE topic_id = ? ORDER BY id", (tid,))],
    }


def remove_topic(owner, topic_id):
    r = _row(owner, topic_id)
    if r is None:
        return False
    tid = r[0]
    q("DELETE FROM prerequisites WHERE topic_id = ? OR requires_id = ?", (tid, tid))
    q("DELETE FROM topic_tags WHERE topic_id = ?", (tid,))
    q("DELETE FROM resources WHERE topic_id = ?", (tid,))
    q("DELETE FROM topics WHERE id = ?", (tid,))
    return True


def set_learned(owner, topic_id, learned):
    r = _row(owner, topic_id)
    if r is None:
        return False
    q("UPDATE topics SET learned = ? WHERE id = ?", (1 if learned else 0, r[0]))
    return True


def add_resource(owner, topic_id, title, url):
    r = _row(owner, topic_id)
    t, u = title.strip(), url.strip()
    if r is None or not t or not u:
        return False
    q("INSERT INTO resources (topic_id, title, url) VALUES (?, ?, ?)", (r[0], t, u))
    return True


def tagged(owner, tag):
    rows = q(
        "SELECT t.id, t.name, t.learned FROM topics t JOIN topic_tags g ON g.topic_id = t.id WHERE t.owner = ? AND g.tag = ?",
        (owner, tag.strip().lower()),
    )
    return _summaries(rows)


def add_prerequisite(owner, topic_id, requires_id):
    a, b = _row(owner, topic_id), _row(owner, requires_id)
    if a is None or b is None or a[0] == b[0] or b[0] in _needs(a[0]):
        return False
    if a[0] in _needed(b[0], 10_000):
        return False
    q("INSERT INTO prerequisites (topic_id, requires_id) VALUES (?, ?)", (a[0], b[0]))
    return True


def remove_prerequisite(owner, topic_id, requires_id):
    a, b = _row(owner, topic_id), _row(owner, requires_id)
    if a is None or b is None or b[0] not in _needs(a[0]):
        return False
    q("DELETE FROM prerequisites WHERE topic_id = ? AND requires_id = ?", (a[0], b[0]))
    return True


def prerequisites(owner, topic_id, depth):
    r = _row(owner, topic_id)
    if r is None or depth < 1:
        return []
    return [x[1] for x in sorted(_many(_needed(r[0], depth)), key=lambda x: x[1].lower())]


def study_order(owner, topic_id):
    r = _row(owner, topic_id)
    if r is None:
        return []
    rows = {x[0]: x for x in _many(_needed(r[0], 10_000) + [r[0]]) if not x[2]}
    order = []
    while len(order) < len(rows):
        free = [t for t in rows if t not in order and all(n in order or n not in rows for n in _needs(t))]
        order.append(min(free, key=lambda t: rows[t][1].lower()))
    return [rows[t][1] for t in order]


def related(owner, topic_id):
    r = _row(owner, topic_id)
    if r is None:
        return []
    rows = q(
        "SELECT o.topic_id, COUNT(*) FROM topic_tags m JOIN topic_tags o ON o.tag = m.tag "
        "JOIN topics t ON t.id = o.topic_id "
        "WHERE m.topic_id = ? AND o.topic_id != ? AND t.owner = ? GROUP BY o.topic_id",
        (r[0], r[0], owner),
    )
    shared = {x[0]: x[1] for x in rows}
    names = {x[0]: x[1] for x in _many(list(shared))}
    return [names[t] for t in sorted(shared, key=lambda t: (-shared[t], names[t].lower()))]


def ready(owner):
    rows = q("SELECT id, name, learned FROM topics WHERE owner = ?", (owner,))
    learned = {x[0] for x in rows if x[2]}
    return _summaries([x for x in rows if not x[2] and all(n in learned for n in _needs(x[0]))])


def needs_first(owner, topic):
    rows = q("SELECT id FROM topics WHERE owner = ? AND lower(name) = ?", (owner, topic.strip().lower()))
    if not rows:
        return []
    return [x[1] for x in sorted(_many(_needs(rows[0][0])), key=lambda x: x[1].lower())]
