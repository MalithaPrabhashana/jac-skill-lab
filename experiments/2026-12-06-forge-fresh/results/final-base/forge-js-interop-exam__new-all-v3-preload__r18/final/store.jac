node Entry {
    has text: str,
        created_at: int;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    import time;
    now: int = int(time.time());
    return root ++> Entry(text=text.strip(), created_at=now);
}

def:protect list_entries -> list[Entry] {
    entries = [root -->][?:Entry];
    return sorted(entries, key=lambda (e: Entry) -> int { return -e.created_at; });
}

def:protect get_entry(entry_id: str) -> Entry | None {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            return e;
        }
    }
    return None;
}

def:protect update_entry(entry_id: str, text: str) -> bool {
    if not text.strip() { return False; }
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            e.text = text.strip();
            return True;
        }
    }
    return False;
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
