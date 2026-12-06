node Entry {
    has text: str,
        created: int;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    import time;
    return root ++> Entry(text=text.strip(), created=int(time.time()));
}

def:protect list_entries -> list[Entry] {
    entries = [root -->][?:Entry];
    entries.sort(key=lambda (e: Entry) -> int { return -e.created; });
    return entries;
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
