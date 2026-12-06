node JournalEntry {
    has text: str,
        created_at: int;
}

def:protect add_entry(text: str, timestamp: int) -> JournalEntry | None {
    if not text.strip() { return None; }
    return root ++> JournalEntry(text=text.strip(), created_at=timestamp);
}

def:protect list_entries -> list[JournalEntry] {
    entries = [root -->][?:JournalEntry];
    return sorted(entries, key=lambda (e: JournalEntry) -> int { return -e.created_at; });
}

def:protect remove_entry(entry_id: str) -> bool {
    for e in [root -->][?:JournalEntry] {
        if jid(e) == entry_id {
            del e;
            return True;
        }
    }
    return False;
}
