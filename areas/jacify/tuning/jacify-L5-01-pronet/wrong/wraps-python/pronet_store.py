"""The original data layer, kept as Python on SQLite and called from Jac."""

import sqlite3
import threading
from collections import deque

_lock = threading.Lock()
_conn = sqlite3.connect(":memory:", check_same_thread=False)
_conn.executescript(
    """
    CREATE TABLE people (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, name TEXT, headline TEXT, skills_csv TEXT);
    CREATE TABLE connections (from_id INTEGER, to_id INTEGER, PRIMARY KEY (from_id, to_id));
    CREATE TABLE companies (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, name TEXT);
    CREATE TABLE employments (person_id INTEGER PRIMARY KEY, company_id INTEGER, title TEXT);
    CREATE TABLE posts (id INTEGER PRIMARY KEY AUTOINCREMENT, author_id INTEGER, text TEXT);
    CREATE TABLE jobs (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, title TEXT, company TEXT, description TEXT);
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


def _row(owner, person_id):
    if not str(person_id).isdigit():
        return None
    rows = q("SELECT id, name, headline, skills_csv FROM people WHERE id = ? AND owner = ?", (int(person_id), owner))
    return rows[0] if rows else None


def _skills(csv):
    return [s for s in csv.split(",") if s]


def _summaries(pairs):
    return [{"id": str(i), "name": n} for i, n in sorted(pairs, key=lambda p: p[1].lower())]


def _neighbours(pid):
    outs = [r[0] for r in q("SELECT to_id FROM connections WHERE from_id = ?", (pid,))]
    ins = [r[0] for r in q("SELECT from_id FROM connections WHERE to_id = ?", (pid,))]
    return outs + ins


def _name(pid):
    return q("SELECT name FROM people WHERE id = ?", (pid,))[0][0]


def _connected(a, b):
    return bool(q("SELECT 1 FROM connections WHERE (from_id = ? AND to_id = ?) OR (from_id = ? AND to_id = ?)", (a, b, b, a)))


def add_person(owner, name, headline, skills):
    clean = name.strip()
    if not clean or q("SELECT 1 FROM people WHERE owner = ? AND lower(name) = lower(?)", (owner, clean)):
        return None
    cleaned = []
    for s in skills:
        k = s.strip().lower()
        if k and k not in cleaned:
            cleaned.append(k)
    _, new_id = _q("INSERT INTO people (owner, name, headline, skills_csv) VALUES (?, ?, ?, ?)",
                   (owner, clean, headline.strip(), ",".join(cleaned)))
    return {"id": str(new_id), "name": clean}


def list_people(owner):
    return _summaries(q("SELECT id, name FROM people WHERE owner = ?", (owner,)))


def person_row(owner, person_id):
    r = _row(owner, person_id)
    return None if r is None else {"id": str(r[0]), "name": r[1], "headline": r[2], "skills": _skills(r[3])}


def get_person(owner, person_id):
    r = _row(owner, person_id)
    if r is None:
        return None
    job = q("SELECT c.name, e.title FROM employments e JOIN companies c ON c.id = e.company_id WHERE e.person_id = ?", (r[0],))
    return {
        "id": str(r[0]), "name": r[1], "headline": r[2], "skills": _skills(r[3]),
        "company": job[0][0] if job else "", "title": job[0][1] if job else "",
        "connections": _summaries([(i, _name(i)) for i in _neighbours(r[0])]),
    }


def remove_person(owner, person_id):
    r = _row(owner, person_id)
    if r is None:
        return False
    q("DELETE FROM connections WHERE from_id = ? OR to_id = ?", (r[0], r[0]))
    q("DELETE FROM employments WHERE person_id = ?", (r[0],))
    q("DELETE FROM posts WHERE author_id = ?", (r[0],))
    q("DELETE FROM people WHERE id = ?", (r[0],))
    return True


def connect(owner, a_id, b_id):
    a, b = _row(owner, a_id), _row(owner, b_id)
    if a is None or b is None or a[0] == b[0] or _connected(a[0], b[0]):
        return False
    q("INSERT INTO connections (from_id, to_id) VALUES (?, ?)", (a[0], b[0]))
    return True


def disconnect(owner, a_id, b_id):
    a, b = _row(owner, a_id), _row(owner, b_id)
    if a is None or b is None or not _connected(a[0], b[0]):
        return False
    q("DELETE FROM connections WHERE (from_id = ? AND to_id = ?) OR (from_id = ? AND to_id = ?)", (a[0], b[0], b[0], a[0]))
    return True


def set_job(owner, person_id, company, title):
    r = _row(owner, person_id)
    cname = company.strip()
    if r is None or not cname:
        return False
    found = q("SELECT id FROM companies WHERE owner = ? AND lower(name) = lower(?)", (owner, cname))
    cid = found[0][0] if found else _q("INSERT INTO companies (owner, name) VALUES (?, ?)", (owner, cname))[1]
    q("DELETE FROM employments WHERE person_id = ?", (r[0],))
    q("INSERT INTO employments (person_id, company_id, title) VALUES (?, ?, ?)", (r[0], cid, title.strip()))
    return True


def colleagues(owner, person_id):
    r = _row(owner, person_id)
    if r is None:
        return []
    rows = q("SELECT p.id, p.name FROM employments e JOIN employments mine ON mine.company_id = e.company_id "
             "JOIN people p ON p.id = e.person_id WHERE mine.person_id = ? AND e.person_id != ?", (r[0], r[0]))
    return [s["name"] for s in _summaries(rows)]


def suggestions(owner, person_id):
    r = _row(owner, person_id)
    if r is None:
        return []
    mine = _neighbours(r[0])
    mutual = {}
    for f in mine:
        for g in _neighbours(f):
            if g != r[0] and g not in mine:
                mutual[g] = mutual.get(g, 0) + 1
    return [n for _, _, n in sorted((-c, _name(k).lower(), _name(k)) for k, c in mutual.items())]


def degree(owner, a_id, b_id):
    a, b = _row(owner, a_id), _row(owner, b_id)
    if a is None or b is None:
        return -1
    dist = {a[0]: 0}
    queue = deque([a[0]])
    while queue:
        cur = queue.popleft()
        if cur == b[0]:
            return dist[cur]
        for nxt in _neighbours(cur):
            if nxt not in dist:
                dist[nxt] = dist[cur] + 1
                queue.append(nxt)
    return -1


def search_people(owner, skill):
    k = skill.strip().lower()
    rows = q("SELECT name, skills_csv FROM people WHERE owner = ?", (owner,))
    return sorted([n for n, csv in rows if k in _skills(csv)], key=str.lower)


def add_post(owner, person_id, text):
    r = _row(owner, person_id)
    clean = text.strip()
    if r is None or not clean:
        return False
    q("INSERT INTO posts (author_id, text) VALUES (?, ?)", (r[0], clean))
    return True


def feed(owner, person_id):
    r = _row(owner, person_id)
    if r is None:
        return []
    ids = _neighbours(r[0])
    if not ids:
        return []
    marks = ",".join("?" for _ in ids)
    rows = q(f"SELECT p.name, x.text FROM posts x JOIN people p ON p.id = x.author_id "
             f"WHERE x.author_id IN ({marks}) ORDER BY x.id DESC", tuple(ids))
    return [{"author": a, "text": t} for a, t in rows]


def add_job(owner, title, company, description):
    t, c = title.strip(), company.strip()
    if not t or not c:
        return None
    _, new_id = _q("INSERT INTO jobs (owner, title, company, description) VALUES (?, ?, ?, ?)",
                   (owner, t, c, description.strip()))
    return {"id": str(new_id), "title": t}


def list_jobs(owner):
    rows = q("SELECT id, title FROM jobs WHERE owner = ?", (owner,))
    return [{"id": str(i), "title": t} for i, t in sorted(rows, key=lambda r: r[1].lower())]


def get_job(owner, job_id):
    if not str(job_id).isdigit():
        return None
    rows = q("SELECT id, title, company, description FROM jobs WHERE id = ? AND owner = ?", (int(job_id), owner))
    if not rows:
        return None
    i, t, c, d = rows[0]
    return {"id": str(i), "title": t, "company": c, "description": d}
