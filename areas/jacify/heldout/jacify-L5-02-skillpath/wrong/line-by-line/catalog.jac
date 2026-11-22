"""The original SQL data layer, translated line by line into Jac on sqlite3."""

import sqlite3;
import threading;

obj Resource {
    has title: str = "",
        url: str = "";
}

obj TopicSummary {
    has id: str = "",
        name: str = "",
        learned: bool = False;
}

obj TopicView {
    has id: str = "",
        name: str = "",
        summary: str = "",
        hours: int = 0,
        tags: list[str] = [],
        learned: bool = False,
        requires: list[TopicSummary] = [],
        unlocks: list[TopicSummary] = [],
        resources: list[Resource] = [];
}

glob _lock = threading.Lock(),
     _conn = sqlite3.connect(":memory:", check_same_thread=False),
     _ready: list[bool] = [];

def run(sql: str, params: any = ()) -> any {
    with _lock {
        if len(_ready) == 0 {
            _conn.executescript(
                "CREATE TABLE topics (id INTEGER PRIMARY KEY AUTOINCREMENT, owner TEXT, name TEXT, summary TEXT, hours INTEGER, learned INTEGER DEFAULT 0);"
                + "CREATE TABLE prerequisites (topic_id INTEGER, requires_id INTEGER, PRIMARY KEY (topic_id, requires_id));"
                + "CREATE TABLE topic_tags (topic_id INTEGER, tag TEXT, PRIMARY KEY (topic_id, tag));"
                + "CREATE TABLE resources (id INTEGER PRIMARY KEY AUTOINCREMENT, topic_id INTEGER, title TEXT, url TEXT);"
            );
            _ready.append(True);
        }
        cur = _conn.execute(sql, params);
        rows = cur.fetchall();
        _conn.commit();
        return (rows, cur.lastrowid);
    }
}

def q(sql: str, params: any = ()) -> list[any] {
    return list(run(sql, params)[0]);
}

def owner -> str {
    return jid(root);
}

def row(topic_id: str) -> any {
    if not topic_id.isdigit() {
        return None;
    }
    rows = q("SELECT id, name, summary, hours, learned FROM topics WHERE id = ? AND owner = ?", (int(topic_id), owner()));
    return rows[0] if len(rows) > 0 else None;
}

def lower_name(r: any) -> str {
    return r[1].lower();
}

def summaries(rows: list[any]) -> list[TopicSummary] {
    return [TopicSummary(id=str(r[0]), name=r[1], learned=bool(r[2])) for r in sorted(rows, key=lower_name)];
}

def needs_ids(tid: int) -> list[int] {
    return [r[0] for r in q("SELECT requires_id FROM prerequisites WHERE topic_id = ?", (tid,))];
}

def many(ids: list[int]) -> list[any] {
    if len(ids) == 0 {
        return [];
    }
    marks = ",".join(["?" for _ in ids]);
    return q(f"SELECT id, name, learned FROM topics WHERE id IN ({marks})", tuple(ids));
}

def:protect add_topic(name: str, summary: str, hours: int, tags: list[str]) -> TopicSummary | None {
    clean = name.strip();
    if clean == "" or hours < 0 {
        return None;
    }
    if len(q("SELECT 1 FROM topics WHERE owner = ? AND lower(name) = ?", (owner(), clean.lower()))) > 0 {
        return None;
    }
    tid = run("INSERT INTO topics (owner, name, summary, hours) VALUES (?, ?, ?, ?)", (owner(), clean, summary.strip(), hours))[1];
    for raw in tags {
        tag = raw.strip().lower();
        if tag != "" {
            q("INSERT OR IGNORE INTO topic_tags (topic_id, tag) VALUES (?, ?)", (tid, tag));
        }
    }
    return TopicSummary(id=str(tid), name=clean, learned=False);
}

def:protect list_topics -> list[TopicSummary] {
    return summaries(q("SELECT id, name, learned FROM topics WHERE owner = ?", (owner(),)));
}

def:protect get_topic(topic_id: str) -> TopicView | None {
    r = row(topic_id);
    if r is None {
        return None;
    }
    tid = r[0];
    unlocks = [x[0] for x in q("SELECT topic_id FROM prerequisites WHERE requires_id = ?", (tid,))];
    return TopicView(
        id=str(tid), name=r[1], summary=r[2], hours=r[3], learned=bool(r[4]),
        tags=sorted([x[0] for x in q("SELECT tag FROM topic_tags WHERE topic_id = ?", (tid,))]),
        requires=summaries(many(needs_ids(tid))), unlocks=summaries(many(unlocks)),
        resources=[Resource(title=x[0], url=x[1]) for x in q("SELECT title, url FROM resources WHERE topic_id = ? ORDER BY id", (tid,))]
    );
}

def:protect remove_topic(topic_id: str) -> bool {
    r = row(topic_id);
    if r is None {
        return False;
    }
    tid = r[0];
    q("DELETE FROM prerequisites WHERE topic_id = ? OR requires_id = ?", (tid, tid));
    q("DELETE FROM topic_tags WHERE topic_id = ?", (tid,));
    q("DELETE FROM resources WHERE topic_id = ?", (tid,));
    q("DELETE FROM topics WHERE id = ?", (tid,));
    return True;
}

def:protect set_learned(topic_id: str, learned: bool) -> bool {
    r = row(topic_id);
    if r is None {
        return False;
    }
    q("UPDATE topics SET learned = ? WHERE id = ?", (1 if learned else 0, r[0]));
    return True;
}

def:protect add_resource(topic_id: str, title: str, url: str) -> bool {
    r = row(topic_id);
    t = title.strip();
    u = url.strip();
    if r is None or t == "" or u == "" {
        return False;
    }
    q("INSERT INTO resources (topic_id, title, url) VALUES (?, ?, ?)", (r[0], t, u));
    return True;
}

def:protect tagged(tag: str) -> list[TopicSummary] {
    rows = q(
        "SELECT t.id, t.name, t.learned FROM topics t JOIN topic_tags g ON g.topic_id = t.id WHERE t.owner = ? AND g.tag = ?",
        (owner(), tag.strip().lower())
    );
    return summaries(rows);
}
