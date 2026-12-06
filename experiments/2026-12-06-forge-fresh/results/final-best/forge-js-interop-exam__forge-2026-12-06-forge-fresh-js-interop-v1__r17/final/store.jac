node JournalEntry {
    has text: str,
        created_at: int;
}

def:protect add_entry(text: str, created_at: int) -> JournalEntry | None {
    if not text.strip() { return None; }
    return root ++> JournalEntry(text=text.strip(), created_at=created_at);
}

def:protect list_entries -> list[JournalEntry] {
    return [root -->][?:JournalEntry];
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

def:protect update_entry(entry_id: str, text: str) -> bool {
    if not text.strip() { return False; }
    for e in [root -->][?:JournalEntry] {
        if jid(e) == entry_id {
            e.text = text.strip();
            return True;
        }
    }
    return False;
}
