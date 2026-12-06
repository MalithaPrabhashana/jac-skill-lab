node Entry {
    has text: str,
        created: int;
}

def:protect add_entry(text: str, created: int) -> Entry | None {
    if not text.strip() { return None; }
    return root ++> Entry(text=text.strip(), created=created);
}

def:protect list_entries -> list[Entry] {
    entries: list[Entry] = [root -->][?:Entry];
    return sorted(entries, key=lambda (e: Entry) -> int { return -e.created; });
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
