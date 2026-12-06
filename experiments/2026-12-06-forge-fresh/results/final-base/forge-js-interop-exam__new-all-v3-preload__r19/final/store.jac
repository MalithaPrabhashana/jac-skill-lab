node Entry {
    has text: str,
        created_at: int;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    import time;
    return root ++> Entry(text=text.strip(), created_at=int(time.time() * 1000));
}

def:protect list_entries -> list[Entry] {
    entries = [root -->][?:Entry];
    entries.reverse();
    return entries;
}

def:protect remove_entry(entry_id: str) -> bool {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            del e;
            return True;
        }
    }
    return False;
}

walker:protect AllEntries {
    has reports: list[Entry] = [];

    can start with Root entry { visit [-->][?:Entry]; }
    can each with Entry entry {
        self.reports.append(here);
    }
}
