"""The original SQLite store, translated line by line into Jac."""

import sqlite3;
import threading;

obj PersonSummary {
    has id: str = "",
        name: str = "";
}

obj PersonView {
    has id: str = "",
        name: str = "",
        about: str = "",
        connections: list[PersonSummary] = [];
}

obj Suggestion {
    has name: str = "",
        shared: int = 0;
}

glob _lock = threading.Lock(),
     _conn = sqlite3.connect(":memory:", check_same_thread=False),
     _ready: list[bool] = [];

def q(sql: str, params: any = ()) -> list[any] {
    with _lock {
        if len(_ready) == 0 {
            _conn.executescript(
                "CREATE TABLE people (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, name TEXT, about TEXT);"
                + "CREATE TABLE connections (low_id INTEGER, high_id INTEGER, PRIMARY KEY (low_id, high_id));"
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
    rows = q("SELECT id, name, about FROM people WHERE id = ? AND owner = ?", (int(person_id), owner()));
    return rows[0] if len(rows) > 0 else None;
}

def pair(a: int, b: int) -> tuple[int, int] {
    return (a, b) if a < b else (b, a);
}

def neighbours(pid: int) -> list[int] {
    rows = q(
        "SELECT high_id FROM connections WHERE low_id = ? UNION SELECT low_id FROM connections WHERE high_id = ?",
        (pid, pid)
    );
    return [int(r[0]) for r in rows];
}

def name_of(pid: int) -> str {
    return str(q("SELECT name FROM people WHERE id = ?", (pid, ))[0][0]);
}

def lower_name(s: PersonSummary) -> str {
    return s.name.lower();
}

def summaries(ids: list[int]) -> list[PersonSummary] {
    return sorted([PersonSummary(id=str(i), name=name_of(i)) for i in ids], key=lower_name);
}

def:protect add_person(name: str, about: str) -> PersonSummary | None {
    clean = name.strip();
    if clean == "" {
        return None;
    }
    if len(q("SELECT 1 FROM people WHERE owner = ? AND lower(name) = lower(?)", (owner(), clean))) > 0 {
        return None;
    }
    q("INSERT INTO people (owner, name, about) VALUES (?, ?, ?)", (owner(), clean, about.strip()));
    new_id = q("SELECT max(id) FROM people", ())[0][0];
    return PersonSummary(id=str(new_id), name=clean);
}

def:protect list_people -> list[PersonSummary] {
    return summaries([int(r[0]) for r in q("SELECT id FROM people WHERE owner = ?", (owner(), ))]);
}

def:protect get_person(person_id: str) -> PersonView | None {
    r = row(person_id);
    if r is None {
        return None;
    }
    return PersonView(
        id=str(r[0]), name=str(r[1]), about=str(r[2]), connections=summaries(neighbours(int(r[0])))
    );
}

def:protect remove_person(person_id: str) -> bool {
    r = row(person_id);
    if r is None {
        return False;
    }
    q("DELETE FROM connections WHERE low_id = ? OR high_id = ?", (r[0], r[0]));
    q("DELETE FROM people WHERE id = ?", (r[0], ));
    return True;
}

def:protect connect(a_id: str, b_id: str) -> bool {
    a = row(a_id);
    b = row(b_id);
    if a is None or b is None or a[0] == b[0] {
        return False;
    }
    (low, high) = pair(int(a[0]), int(b[0]));
    if len(q("SELECT 1 FROM connections WHERE low_id = ? AND high_id = ?", (low, high))) > 0 {
        return False;
    }
    q("INSERT INTO connections (low_id, high_id) VALUES (?, ?)", (low, high));
    return True;
}

def:protect disconnect(a_id: str, b_id: str) -> bool {
    a = row(a_id);
    b = row(b_id);
    if a is None or b is None {
        return False;
    }
    (low, high) = pair(int(a[0]), int(b[0]));
    if len(q("SELECT 1 FROM connections WHERE low_id = ? AND high_id = ?", (low, high))) == 0 {
        return False;
    }
    q("DELETE FROM connections WHERE low_id = ? AND high_id = ?", (low, high));
    return True;
}

def suggestion_key(s: Suggestion) -> tuple[int, str] {
    return (-s.shared, s.name.lower());
}

def:protect suggestions(person_id: str) -> list[Suggestion] {
    start = row(person_id);
    if start is None {
        return [];
    }
    me = int(start[0]);
    direct = neighbours(me);
    counts: dict[int, int] = {};
    for f in direct {
        for o in neighbours(f) {
            if o != me and o not in direct {
                counts[o] = counts.get(o, 0) + 1;
            }
        }
    }
    found = [Suggestion(name=name_of(i), shared=c) for (i, c) in counts.items()];
    return sorted(found, key=suggestion_key);
}

def:protect intro_path(from_id: str, to_id: str) -> list[str] {
    start = row(from_id);
    goal = row(to_id);
    if start is None or goal is None {
        return [];
    }
    s = int(start[0]);
    g = int(goal[0]);
    prev: dict[int, int] = {s: -1};
    queue: list[int] = [s];
    while len(queue) > 0 {
        cur = queue.pop(0);
        if cur == g {
            break;
        }
        for nxt in neighbours(cur) {
            if nxt not in prev {
                prev[nxt] = cur;
                queue.append(nxt);
            }
        }
    }
    if g not in prev {
        return [];
    }
    chain: list[str] = [];
    step = g;
    while step != -1 {
        chain.append(name_of(step));
        step = prev[step];
    }
    chain.reverse();
    return chain;
}
