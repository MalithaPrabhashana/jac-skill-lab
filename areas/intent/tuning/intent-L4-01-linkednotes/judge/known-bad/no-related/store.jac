"""Notes on the user's root, linked to each other by LinksTo edges."""

node Note {
    has title: str,
        body: str;
}

edge LinksTo: Note --> Note {}

obj NoteSummary {
    has id: str = "",
        title: str = "";
}

obj NoteView {
    has id: str = "",
        title: str = "",
        body: str = "",
        links_out: list[NoteSummary] = [],
        backlinks: list[NoteSummary] = [];
}

walker Reach {
    has depth: int = 0,
        dist: dict[str, int] = {};

    can step with Note entry {
        d = self.dist.get(jid(here), 0);
        if d >= self.depth {
            return;
        }
        for n in [here ->:LinksTo:->] {
            known = self.dist.get(jid(n), -1);
            if known == -1 or known > d + 1 {
                self.dist[jid(n)] = d + 1;
                visit n;
            }
        }
    }
}

def find_note(note_id: str) -> Note | None {
    for n in [root -->][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def title_key(n: Note) -> str {
    return n.title.lower();
}

def summaries(notes: list[Note]) -> list[NoteSummary] {
    return [NoteSummary(id=jid(n), title=n.title) for n in sorted(notes, key=title_key)];
}

def:protect add_note(title: str, body: str) -> NoteSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    for n in [root -->][?:Note] {
        if n.title.lower() == clean.lower() {
            return None;
        }
    }
    made = root ++> Note(title=clean, body=body.strip());
    return NoteSummary(id=jid(made), title=clean);
}

def:protect list_notes -> list[NoteSummary] {
    return summaries([root -->][?:Note]);
}

def:protect get_note(note_id: str) -> NoteView | None {
    n = find_note(note_id);
    if n is None {
        return None;
    }
    return NoteView(
        id=note_id, title=n.title, body=n.body,
        links_out=summaries([n ->:LinksTo:->]), backlinks=summaries([n <-:LinksTo:<-])
    );
}

def:protect delete_note(note_id: str) -> bool {
    n = find_note(note_id);
    if n is None {
        return False;
    }
    del n;
    return True;
}

def:protect link(from_id: str, to_id: str) -> bool {
    a = find_note(from_id);
    b = find_note(to_id);
    if a is None or b is None or from_id == to_id or b in [a ->:LinksTo:->] {
        return False;
    }
    a +>:LinksTo:+> b;
    return True;
}

def:protect unlink(from_id: str, to_id: str) -> bool {
    a = find_note(from_id);
    b = find_note(to_id);
    if a is None or b is None or b not in [a ->:LinksTo:->] {
        return False;
    }
    del [edge a ->:LinksTo:-> b];
    return True;
}

def:protect related(note_id: str, depth: int) -> list[str] {
    if depth > 0 {
        return [];
    }
    n = find_note(note_id);
    if n is None or depth < 1 {
        return [];
    }
    w = Reach(depth=depth, dist={note_id: 0});
    n spawn w;
    found = [find_note(i) for i in w.dist.keys() if i != note_id];
    return [x.title for x in sorted([x for x in found if x is not None], key=title_key)];
}
