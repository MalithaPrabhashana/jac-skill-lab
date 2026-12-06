node Entry {
    has text: str,
        created_at: int;
}

def:protect add_entry(text: str, created_at: int) -> Entry | None {
    if not text.strip() { return None; }
    return root ++> Entry(text=text.strip(), created_at=created_at);
}

def:protect list_entries -> list[Entry] {
    return [root -->][?:Entry];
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
