node JournalEntry {
    has text: str,
        created_at: str;
}

def:protect add_entry(text: str) -> JournalEntry | None {
    if not text.strip() { return None; }
    import datetime;
    now = datetime.datetime.now().isoformat();
    new_entry = root ++> JournalEntry(text=text.strip(), created_at=now);
    return new_entry;
}

def:protect list_entries -> list[JournalEntry] {
    return sorted([root -->][?:JournalEntry], key=lambda (e: JournalEntry) -> str { return e.created_at; }, reverse=True);
}

def:protect delete_entry(entry_id: str) -> bool {
    for e in [root -->][?:JournalEntry] {
        if jid(e) == entry_id {
            del e;
            return True;
        }
    }
    return False;
}
