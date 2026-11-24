"""People and the connections between them, per user. A connection has no direction."""

from collections import Counter, deque
from typing import Optional

from pydantic import BaseModel

from db import execute, query


class PersonSummary(BaseModel):
    id: str
    name: str


class PersonView(BaseModel):
    id: str
    name: str
    about: str
    connections: list[PersonSummary]


class Suggestion(BaseModel):
    name: str
    shared: int


def _summaries(rows) -> list[PersonSummary]:
    rows = sorted(rows, key=lambda r: r["name"].lower())
    return [PersonSummary(id=str(r["id"]), name=r["name"]) for r in rows]


def _person_row(user_id: int, person_id: str):
    if not str(person_id).isdigit():
        return None
    rows = query("SELECT * FROM people WHERE id = ? AND user_id = ?", (int(person_id), user_id))
    return rows[0] if rows else None


def _pair(a: int, b: int) -> tuple[int, int]:
    return (a, b) if a < b else (b, a)


def _neighbour_ids(pid: int) -> list[int]:
    rows = query(
        "SELECT high_id AS other FROM connections WHERE low_id = ? "
        "UNION SELECT low_id AS other FROM connections WHERE high_id = ?",
        (pid, pid),
    )
    return [r["other"] for r in rows]


def _names(ids) -> dict[int, str]:
    ids = list(ids)
    if not ids:
        return {}
    marks = ",".join("?" for _ in ids)
    rows = query(f"SELECT id, name FROM people WHERE id IN ({marks})", tuple(ids))
    return {r["id"]: r["name"] for r in rows}


def add_person(user_id: int, name: str, about: str) -> Optional[PersonSummary]:
    clean = name.strip()
    if clean == "":
        return None
    dup = query(
        "SELECT id FROM people WHERE user_id = ? AND lower(name) = lower(?)", (user_id, clean)
    )
    if dup:
        return None
    new_id, _ = execute(
        "INSERT INTO people (user_id, name, about) VALUES (?, ?, ?)", (user_id, clean, about.strip())
    )
    return PersonSummary(id=str(new_id), name=clean)


def list_people(user_id: int) -> list[PersonSummary]:
    return _summaries(query("SELECT id, name FROM people WHERE user_id = ?", (user_id,)))


def get_person(user_id: int, person_id: str) -> Optional[PersonView]:
    row = _person_row(user_id, person_id)
    if row is None:
        return None
    names = _names(_neighbour_ids(row["id"]))
    return PersonView(
        id=str(row["id"]),
        name=row["name"],
        about=row["about"],
        connections=_summaries([{"id": i, "name": n} for i, n in names.items()]),
    )


def remove_person(user_id: int, person_id: str) -> bool:
    row = _person_row(user_id, person_id)
    if row is None:
        return False
    execute("DELETE FROM connections WHERE low_id = ? OR high_id = ?", (row["id"], row["id"]))
    execute("DELETE FROM people WHERE id = ?", (row["id"],))
    return True


def connect(user_id: int, a_id: str, b_id: str) -> bool:
    a = _person_row(user_id, a_id)
    b = _person_row(user_id, b_id)
    if a is None or b is None or a["id"] == b["id"]:
        return False
    low, high = _pair(a["id"], b["id"])
    if query("SELECT 1 FROM connections WHERE low_id = ? AND high_id = ?", (low, high)):
        return False
    execute("INSERT INTO connections (low_id, high_id) VALUES (?, ?)", (low, high))
    return True


def disconnect(user_id: int, a_id: str, b_id: str) -> bool:
    a = _person_row(user_id, a_id)
    b = _person_row(user_id, b_id)
    if a is None or b is None:
        return False
    low, high = _pair(a["id"], b["id"])
    _, count = execute("DELETE FROM connections WHERE low_id = ? AND high_id = ?", (low, high))
    return count > 0


def suggestions(user_id: int, person_id: str) -> list[Suggestion]:
    """People the person is not connected to yet, ranked by how many connections they share."""
    start = _person_row(user_id, person_id)
    if start is None:
        return []
    direct = set(_neighbour_ids(start["id"]))
    counts: Counter[int] = Counter()
    for friend in direct:
        for other in _neighbour_ids(friend):
            if other != start["id"] and other not in direct:
                counts[other] += 1
    names = _names(counts.keys())
    found = [Suggestion(name=names[i], shared=c) for i, c in counts.items()]
    return sorted(found, key=lambda s: (-s.shared, s.name.lower()))


def intro_path(user_id: int, from_id: str, to_id: str) -> list[str]:
    """Names along a shortest chain of connections from one person to another, both ends included."""
    start = _person_row(user_id, from_id)
    goal = _person_row(user_id, to_id)
    if start is None or goal is None:
        return []
    prev: dict[int, Optional[int]] = {start["id"]: None}
    queue = deque([start["id"]])
    while queue:
        cur = queue.popleft()
        if cur == goal["id"]:
            break
        for nxt in _neighbour_ids(cur):
            if nxt not in prev:
                prev[nxt] = cur
                queue.append(nxt)
    if goal["id"] not in prev:
        return []
    chain: list[int] = []
    step: Optional[int] = goal["id"]
    while step is not None:
        chain.append(step)
        step = prev[step]
    chain.reverse()
    names = _names(chain)
    return [names[i] for i in chain]
