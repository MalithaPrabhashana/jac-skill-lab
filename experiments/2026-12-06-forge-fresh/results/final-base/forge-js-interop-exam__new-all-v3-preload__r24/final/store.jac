node Entry {
    has text: str,
        created_at: int,
        formatted_date: str;
}

node Draft {
    has text: str = "";
}

def ensure_draft -> Draft {
    drafts: list[Draft] = [root -->][?:Draft];
    if len(drafts) > 0 { return drafts[0]; }
    return root ++> Draft();
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    import time;
    import datetime;
    created_at: int = int(time.time());
    dt = datetime.datetime.fromtimestamp(created_at);
    formatted_date: str = dt.strftime("%Y-%m-%d %H:%M");
    return root ++> Entry(text=text.strip(), created_at=created_at, formatted_date=formatted_date);
}

def:protect list_entries -> list[Entry] {
    entries: list[Entry] = [root -->][?:Entry];
    sorted_entries: list[Entry] = sorted(entries, key=lambda (e: Entry) -> int { return -e.created_at; });
    return sorted_entries;
}

def:protect get_draft -> str {
    draft: Draft = ensure_draft();
    return draft.text;
}

def:protect save_draft(text: str) {
    draft: Draft = ensure_draft();
    draft.text = text;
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
