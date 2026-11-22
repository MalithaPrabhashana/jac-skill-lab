import from datetime { datetime }

node Note {
    has title: str = "";
    has content: str = "";
    has created_at: str = "";
    has updated_at: str = "";
}

edge LinkedTo: Note --> Note {}

obj NoteSummary {
    has id: str, title: str, snippet: str, updated_at: str;
}

obj LinkedNoteView {
    has id: str, title: str;
}

obj NoteDetail {
    has id: str, title: str, content: str, created_at: str, updated_at: str,
        linked_notes: list[LinkedNoteView];
}

obj RelatedNoteView {
    has id: str, title: str, hops: int;
}

def _now -> str {
    return datetime.utcnow().isoformat();
}

def _snippet(text: str) -> str {
    clean = text.strip();
    if len(clean) <= 140 {
        return clean;
    }
    return clean[:140] + "...";
}

def _find_mine(note_id: str) -> Note | None {
    target = jobj(note_id);
    if isinstance(target, Note) {
        for n in [root --> [?:Note]] {
            if jid(n) == note_id {
                return target;
            }
        }
    }
    return None;
}

def _linked_views(n: Note) -> list[LinkedNoteView] {
    seen: list[str] = [];
    views: list[LinkedNoteView] = [];
    neighbors = [n ->:LinkedTo:->] + [n <-:LinkedTo:<-];
    for other in neighbors {
        oid = jid(other);
        if oid not in seen {
            seen.append(oid);
            views.append(LinkedNoteView(id=oid, title=other.title));
        }
    }
    return views;
}

def _to_detail(n: Note) -> NoteDetail {
    return NoteDetail(
        id=jid(n), title=n.title, content=n.content,
        created_at=n.created_at, updated_at=n.updated_at,
        linked_notes=_linked_views(n)
    );
}

def:protect list_notes() -> list[NoteSummary] {
    notes = [root --> [?:Note, -updated_at]];
    return [NoteSummary(id=jid(n), title=n.title, snippet=_snippet(n.content), updated_at=n.updated_at) for n in notes];
}

def:protect get_note(note_id: str) -> NoteDetail | None {
    n = _find_mine(note_id);
    if n is None {
        return None;
    }
    return _to_detail(n);
}

def:protect create_note(title: str, content: str) -> NoteDetail {
    ts = _now();
    clean_title = title.strip();
    if len(clean_title) == 0 {
        clean_title = "Untitled note";
    }
    n = root ++> Note(title=clean_title, content=content, created_at=ts, updated_at=ts);
    return _to_detail(n);
}

def:protect update_note(note_id: str, title: str, content: str) -> NoteDetail | None {
    n = _find_mine(note_id);
    if n is None {
        return None;
    }
    clean_title = title.strip();
    if len(clean_title) == 0 {
        clean_title = "Untitled note";
    }
    n.title = clean_title;
    n.content = content;
    n.updated_at = _now();
    return _to_detail(n);
}

def:protect delete_note(note_id: str) -> bool {
    n = _find_mine(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}

def:protect link_notes(from_id: str, to_id: str) -> bool {
    a = _find_mine(from_id);
    b = _find_mine(to_id);
    if a is None or b is None or from_id == to_id {
        return False;
    }
    if len([edge a ->:LinkedTo:-> b]) > 0 or len([edge b ->:LinkedTo:-> a]) > 0 {
        return True;
    }
    a +>:LinkedTo():+> b;
    return True;
}

def:protect unlink_notes(from_id: str, to_id: str) -> bool {
    a = _find_mine(from_id);
    b = _find_mine(to_id);
    if a is None or b is None {
        return False;
    }
    del [edge a ->:LinkedTo:-> b];
    del [edge b ->:LinkedTo:-> a];
    return True;
}

def:protect related_notes(note_id: str) -> list[RelatedNoteView] {
    start = _find_mine(note_id);
    if start is None {
        return [];
    }
    start_id = jid(start);
    visited: dict[str, int] = {start_id: 0};
    frontier: list[Note] = [start];
    hop = 0;
    max_hops = 6;
    while len(frontier) > 0 and hop < max_hops {
        hop += 1;
        next_frontier: list[Note] = [];
        for n in frontier {
            neighbors = [n ->:LinkedTo:->] + [n <-:LinkedTo:<-];
            for nb in neighbors {
                nid = jid(nb);
                if nid not in visited {
                    visited[nid] = hop;
                    next_frontier.append(nb);
                }
            }
        }
        frontier = next_frontier;
    }
    results: list[RelatedNoteView] = [];
    for n in [root --> [?:Note]] {
        nid = jid(n);
        if nid in visited and nid != start_id {
            results.append(RelatedNoteView(id=nid, title=n.title, hops=visited[nid]));
        }
    }
    results.sort(key=lambda (r: RelatedNoteView) { r.hops; });
    return results;
}
