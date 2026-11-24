import from .models { Note }
import from .notes { get_note }

walker RelatedNotes {
    has depth: int = 0,
        max_depth: int = 2,
        seen: list[str] = [],
        reports: list[Note] = [];

    can start with Note entry {
        here_id = jid(here);
        if here_id not in self.seen {
            self.seen.append(here_id);
            if self.depth < self.max_depth {
                self.reports.append(here);
                self.depth += 1;
                visit [here -->][?:Note];
                self.depth -= 1;
            }
        }
    }

    can step with Note entry {
        here_id = jid(here);
        if here_id not in self.seen {
            self.seen.append(here_id);
            if self.depth < self.max_depth {
                self.reports.append(here);
                self.depth += 1;
                visit [here -->][?:Note];
                self.depth -= 1;
            }
        }
    }
}

def:protect get_related_notes(note_id: str, depth: int = 2) -> list[Note] {
    note = get_note(note_id);
    if note is None { return []; }
    w = RelatedNotes(max_depth=depth);
    note spawn w;
    exclude_id = note_id;
    return [n for n in w.reports if jid(n) != exclude_id];
}
