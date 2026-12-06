node JournalEntry {
    has text: str,
        created: int;
}

def:protect add_entry(text: str) -> JournalEntry | None {
    if not text.strip() { return None; }
    import time;
    return root ++> JournalEntry(text=text.strip(), created=int(time.time()));
}

def:protect list_entries -> list[JournalEntry] {
    entries: list[JournalEntry] = [root -->][?:JournalEntry];
    return sorted(entries, key=lambda (e: JournalEntry) -> int { return -e.created; });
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
