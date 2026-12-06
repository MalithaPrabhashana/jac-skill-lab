node Entry {
    has text: str,
        created_at: int;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    return root ++> Entry(text=text.strip(), created_at=0);
}

def:protect list_entries -> list[Entry] {
    return [root -->][?:Entry];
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
