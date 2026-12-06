node Entry {
    has text: str,
        created_at: int,
        formatted_at: str = "";
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    import time;
    import datetime;
    ts = int(time.time());
    dt = str(datetime.datetime.fromtimestamp(ts, tz=datetime.timezone.utc).strftime("%Y-%m-%d %H:%M"));
    return root ++> Entry(text=text.strip(), created_at=ts, formatted_at=dt);
}

def:protect list_entries -> list[Entry] {
    entries = [root -->][?:Entry];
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
