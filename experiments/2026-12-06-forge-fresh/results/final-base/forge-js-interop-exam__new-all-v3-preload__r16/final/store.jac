node Entry {
    has text: str,
        order: int = 0;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    entries: list[Entry] = [root -->][?:Entry];
    order: int = len(entries);
    return root ++> Entry(text=text.strip(), order=order);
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
