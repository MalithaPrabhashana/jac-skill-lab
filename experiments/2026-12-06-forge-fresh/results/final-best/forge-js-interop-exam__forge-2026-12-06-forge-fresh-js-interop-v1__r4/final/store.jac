node Entry {
    has text: str,
        created_at: int;
}

def:protect add_entry(text: str, created_at: int) -> Entry | None {
    if not text.strip() { return None; }
    return root ++> Entry(text=text.strip(), created_at=created_at);
}

def:protect list_entries -> list[Entry] {
    entries: list[Entry] = [root -->][?:Entry];
    return sorted(entries, key=lambda (e: Entry) -> int { return -e.created_at; });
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
