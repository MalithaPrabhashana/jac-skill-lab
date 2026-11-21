"""Notes and the links between them, per user."""

from collections import deque
from typing import Optional

from pydantic import BaseModel

from db import execute, query


class NoteSummary(BaseModel):
    id: str
    title: str


class NoteView(BaseModel):
    id: str
    title: str
    body: str
    links_out: list[NoteSummary]
    backlinks: list[NoteSummary]


def _summaries(rows) -> list[NoteSummary]:
    rows = sorted(rows, key=lambda r: r["title"].lower())
    return [NoteSummary(id=str(r["id"]), title=r["title"]) for r in rows]


def _note_row(user_id: int, note_id: str):
    if not str(note_id).isdigit():
        return None
    rows = query("SELECT * FROM notes WHERE id = ? AND user_id = ?", (int(note_id), user_id))
    return rows[0] if rows else None


def add_note(user_id: int, title: str, body: str) -> Optional[NoteSummary]:
    clean = title.strip()
    if clean == "":
        return None
    dup = query(
        "SELECT id FROM notes WHERE user_id = ? AND lower(title) = lower(?)", (user_id, clean)
    )
    if dup:
        return None
    new_id, _ = execute(
        "INSERT INTO notes (user_id, title, body) VALUES (?, ?, ?)", (user_id, clean, body.strip())
    )
    return NoteSummary(id=str(new_id), title=clean)


def list_notes(user_id: int) -> list[NoteSummary]:
    return _summaries(query("SELECT id, title FROM notes WHERE user_id = ?", (user_id,)))


def get_note(user_id: int, note_id: str) -> Optional[NoteView]:
    row = _note_row(user_id, note_id)
    if row is None:
        return None
    out = query(
        "SELECT n.id, n.title FROM links l JOIN notes n ON n.id = l.to_id WHERE l.from_id = ?",
        (row["id"],),
    )
    back = query(
        "SELECT n.id, n.title FROM links l JOIN notes n ON n.id = l.from_id WHERE l.to_id = ?",
        (row["id"],),
    )
    return NoteView(
        id=str(row["id"]),
        title=row["title"],
        body=row["body"],
        links_out=_summaries(out),
        backlinks=_summaries(back),
    )


def delete_note(user_id: int, note_id: str) -> bool:
    row = _note_row(user_id, note_id)
    if row is None:
        return False
    execute("DELETE FROM links WHERE from_id = ? OR to_id = ?", (row["id"], row["id"]))
    execute("DELETE FROM notes WHERE id = ?", (row["id"],))
    return True


def link(user_id: int, from_id: str, to_id: str) -> bool:
    a = _note_row(user_id, from_id)
    b = _note_row(user_id, to_id)
    if a is None or b is None or a["id"] == b["id"]:
        return False
    if query("SELECT 1 FROM links WHERE from_id = ? AND to_id = ?", (a["id"], b["id"])):
        return False
    execute("INSERT INTO links (from_id, to_id) VALUES (?, ?)", (a["id"], b["id"]))
    return True


def unlink(user_id: int, from_id: str, to_id: str) -> bool:
    a = _note_row(user_id, from_id)
    b = _note_row(user_id, to_id)
    if a is None or b is None:
        return False
    _, count = execute("DELETE FROM links WHERE from_id = ? AND to_id = ?", (a["id"], b["id"]))
    return count > 0


def related(user_id: int, note_id: str, depth: int) -> list[str]:
    """Titles of notes reachable by following links forwards, at most `depth` links away."""
    start = _note_row(user_id, note_id)
    if start is None or depth < 1:
        return []
    dist = {start["id"]: 0}
    queue = deque([start["id"]])
    while queue:
        cur = queue.popleft()
        if dist[cur] >= depth:
            continue
        for r in query("SELECT to_id FROM links WHERE from_id = ?", (cur,)):
            if r["to_id"] not in dist:
                dist[r["to_id"]] = dist[cur] + 1
                queue.append(r["to_id"])
    ids = [i for i in dist if i != start["id"]]
    if not ids:
        return []
    marks = ",".join("?" for _ in ids)
    rows = query(f"SELECT title FROM notes WHERE id IN ({marks})", tuple(ids))
    return sorted((r["title"] for r in rows), key=str.lower)
