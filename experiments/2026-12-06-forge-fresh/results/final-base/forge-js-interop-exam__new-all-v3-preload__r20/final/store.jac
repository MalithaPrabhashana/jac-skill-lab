node Entry {
    has text: str,
        created_at: int;
}

def:pub add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    import time;
    ts_ms: int = int(time.time() * 1000);
    return root ++> Entry(text=text.strip(), created_at=ts_ms);
}

def:pub list_entries -> list[Entry] {
    entries = [root -->][?:Entry];
    return sorted(entries, key=lambda (e: Entry) -> int { return -e.created_at; });
}

def:pub remove_entry(entry_id: str) -> bool {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            del e;
            return True;
        }
    }
    return False;
}
