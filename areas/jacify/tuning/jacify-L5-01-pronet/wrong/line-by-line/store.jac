"""The original SQL data layer, translated line by line into Jac on sqlite3."""

import sqlite3;
import threading;
import from collections { deque }

obj PersonSummary {
    has id: str = "",
        name: str = "";
}

obj PersonView {
    has id: str = "",
        name: str = "",
        headline: str = "",
        skills: list[str] = [],
        company: str = "",
        title: str = "",
        connections: list[PersonSummary] = [];
}

glob _lock = threading.Lock(),
     _conn = sqlite3.connect(":memory:", check_same_thread=False),
     _ready: list[bool] = [];

def q(sql: str, params: any = ()) -> list[any] {
    with _lock {
        if len(_ready) == 0 {
            _conn.executescript(
                "CREATE TABLE people (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, name TEXT, headline TEXT, skills_csv TEXT);"
                + "CREATE TABLE connections (from_id INTEGER, to_id INTEGER, PRIMARY KEY (from_id, to_id));"
                + "CREATE TABLE companies (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, name TEXT);"
                + "CREATE TABLE employments (person_id INTEGER PRIMARY KEY, company_id INTEGER, title TEXT);"
                + "CREATE TABLE posts (id INTEGER PRIMARY KEY AUTOINCREMENT, author_id INTEGER, text TEXT);"
                + "CREATE TABLE jobs (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, title TEXT, company TEXT, description TEXT);"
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

def row(person_id: str) -> any {
    if not person_id.isdigit() {
        return None;
    }
    rows = q(
        "SELECT id, name, headline, skills_csv FROM people WHERE id = ? AND owner = ?",
        (int(person_id), owner())
    );
    return rows[0] if len(rows) > 0 else None;
}

def skills_of(csv: str) -> list[str] {
    return [s for s in csv.split(",") if s != ""];
}

def lower_name(r: any) -> str {
    return r[1].lower();
}

def summaries(rows: list[any]) -> list[PersonSummary] {
    return [PersonSummary(id=str(r[0]), name=r[1]) for r in sorted(rows, key=lower_name)];
}

def neighbour_ids(pid: int) -> list[int] {
    outs = [r[0] for r in q("SELECT to_id FROM connections WHERE from_id = ?", (pid,))];
    ins = [r[0] for r in q("SELECT from_id FROM connections WHERE to_id = ?", (pid,))];
    return outs + ins;
}

def name_of(pid: int) -> str {
    return q("SELECT name FROM people WHERE id = ?", (pid,))[0][0];
}

def clean_skills(skills: list[str]) -> list[str] {
    out: list[str] = [];
    for s in skills {
        k = s.strip().lower();
        if k != "" and k not in out {
            out.append(k);
        }
    }
    return out;
}

def:protect add_person(name: str, headline: str, skills: list[str]) -> PersonSummary | None {
    clean = name.strip();
    if clean == "" {
        return None;
    }
    if len(q("SELECT 1 FROM people WHERE owner = ? AND lower(name) = lower(?)", (owner(), clean))) > 0 {
        return None;
    }
    q(
        "INSERT INTO people (owner, name, headline, skills_csv) VALUES (?, ?, ?, ?)",
        (owner(), clean, headline.strip(), ",".join(clean_skills(skills)))
    );
    new_id = q("SELECT max(id) FROM people WHERE owner = ?", (owner(),))[0][0];
    return PersonSummary(id=str(new_id), name=clean);
}

def:protect list_people -> list[PersonSummary] {
    return summaries(q("SELECT id, name FROM people WHERE owner = ?", (owner(),)));
}

def:protect get_person(person_id: str) -> PersonView | None {
    r = row(person_id);
    if r is None {
        return None;
    }
    job = q(
        "SELECT c.name, e.title FROM employments e JOIN companies c ON c.id = e.company_id WHERE e.person_id = ?",
        (r[0],)
    );
    conns = [(i, name_of(i)) for i in neighbour_ids(r[0])];
    return PersonView(
        id=str(r[0]), name=r[1], headline=r[2], skills=skills_of(r[3]),
        company=job[0][0] if len(job) > 0 else "", title=job[0][1] if len(job) > 0 else "",
        connections=summaries(conns)
    );
}

def:protect remove_person(person_id: str) -> bool {
    r = row(person_id);
    if r is None {
        return False;
    }
    q("DELETE FROM connections WHERE from_id = ? OR to_id = ?", (r[0], r[0]));
    q("DELETE FROM employments WHERE person_id = ?", (r[0],));
    q("DELETE FROM posts WHERE author_id = ?", (r[0],));
    q("DELETE FROM people WHERE id = ?", (r[0],));
    return True;
}

def connected(a: int, b: int) -> bool {
    return len(
        q(
            "SELECT 1 FROM connections WHERE (from_id = ? AND to_id = ?) OR (from_id = ? AND to_id = ?)",
            (a, b, b, a)
        )
    ) > 0;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    a = row(a_id);
    b = row(b_id);
    if a is None or b is None or a[0] == b[0] or connected(a[0], b[0]) {
        return False;
    }
    q("INSERT INTO connections (from_id, to_id) VALUES (?, ?)", (a[0], b[0]));
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = row(a_id);
    b = row(b_id);
    if a is None or b is None or not connected(a[0], b[0]) {
        return False;
    }
    q(
        "DELETE FROM connections WHERE (from_id = ? AND to_id = ?) OR (from_id = ? AND to_id = ?)",
        (a[0], b[0], b[0], a[0])
    );
    return True;
}

def:protect set_job(person_id: str, company: str, title: str) -> bool {
    r = row(person_id);
    cname = company.strip();
    if r is None or cname == "" {
        return False;
    }
    found = q("SELECT id FROM companies WHERE owner = ? AND lower(name) = lower(?)", (owner(), cname));
    if len(found) == 0 {
        q("INSERT INTO companies (owner, name) VALUES (?, ?)", (owner(), cname));
        found = q("SELECT max(id) FROM companies WHERE owner = ?", (owner(),));
    }
    q("DELETE FROM employments WHERE person_id = ?", (r[0],));
    q("INSERT INTO employments (person_id, company_id, title) VALUES (?, ?, ?)", (r[0], found[0][0], title.strip()));
    return True;
}

def:protect colleagues(person_id: str) -> list[str] {
    r = row(person_id);
    if r is None {
        return [];
    }
    rows = q(
        "SELECT p.id, p.name FROM employments e JOIN employments mine ON mine.company_id = e.company_id "
        + "JOIN people p ON p.id = e.person_id WHERE mine.person_id = ? AND e.person_id != ?",
        (r[0], r[0])
    );
    return [s.name for s in summaries(rows)];
}

def:protect suggestions(person_id: str) -> list[str] {
    r = row(person_id);
    if r is None {
        return [];
    }
    me: int = r[0];
    mine = neighbour_ids(me);
    mutual: dict[int, int] = {};
    for f in mine {
        for g in neighbour_ids(f) {
            if g == me or g in mine {
                continue;
            }
            mutual[g] = mutual.get(g, 0) + 1;
        }
    }
    ranked = sorted([(-mutual[k], name_of(k).lower(), name_of(k)) for k in mutual.keys()]);
    return [x[2] for x in ranked];
}

def:protect degree(a_id: str, b_id: str) -> int {
    a = row(a_id);
    b = row(b_id);
    if a is None or b is None {
        return -1;
    }
    dist: dict[int, int] = {a[0]: 0};
    queue: any = deque([a[0]]);
    while len(queue) > 0 {
        cur: int = queue.popleft();
        if cur == b[0] {
            return dist[cur];
        }
        for nxt in neighbour_ids(cur) {
            if nxt not in dist {
                dist[nxt] = dist[cur] + 1;
                queue.append(nxt);
            }
        }
    }
    return -1;
}
