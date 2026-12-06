import time;

node Entry {
    has text: str,
        created_at: float;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    ts: float = time.time() * 1000.0;
    return root ++> Entry(text=text.strip(), created_at=ts);
}

def:protect list_entries -> list[Entry] {
    entries: list[Entry] = [root -->][?:Entry];
    return sorted(entries, key=lambda (e: Entry) -> float { return -e.created_at; });
}

def:protect delete_entry(entry_id: str) -> bool {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            del e;
            return True;
        }
    }
    return False;
}

walker:protect ListEntries {
    has reports: list[Entry] = [];

    can start with Root entry { visit [-->][?:Entry]; }
    can each with Entry entry { report here; }
}
