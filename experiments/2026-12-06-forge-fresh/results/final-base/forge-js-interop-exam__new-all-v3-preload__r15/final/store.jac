node Entry {
    has text: str,
        created: float,
        updated: float;
}

def:pub format_date(ts: float) -> str {
    import datetime;
    dt = datetime.datetime.fromtimestamp(ts);
    return dt.strftime("%Y-%m-%d %H:%M");
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    now = __import__('time').time();
    return root ++> Entry(text=text.strip(), created=now, updated=now);
}

def:protect update_entry(entry_id: str, text: str) -> bool {
    if not text.strip() { return False; }
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            e.text = text.strip();
            e.updated = __import__('time').time();
            return True;
        }
    }
    return False;
}

def:protect list_entries -> list[Entry] {
    return sorted([root -->][?:Entry], key=lambda (e: Entry) -> float { return -e.updated; });
}

def:protect get_entry(entry_id: str) -> Entry | None {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            return e;
        }
    }
    return None;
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
