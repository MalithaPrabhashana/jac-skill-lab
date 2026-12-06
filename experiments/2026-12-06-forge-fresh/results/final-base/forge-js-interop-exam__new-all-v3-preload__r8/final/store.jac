node Entry {
    has text: str,
        created_at: int;
}

node Draft {
    has text: str;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    import os;
    ts: int = int(os.time());
    return root ++> Entry(text=text.strip(), created_at=ts);
}

def:protect list_entries -> list[Entry] {
    entries: list[Entry] = [root -->][?:Entry];
    entries.sort(key=lambda (e: Entry) -> int { return -e.created_at; });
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

def:protect save_draft(text: str) -> None {
    drafts: list[Draft] = [root -->][?:Draft];
    if len(drafts) == 0 {
        root ++> Draft(text=text);
    } else {
        drafts[0].text = text;
    }
}

def:protect get_draft -> str {
    drafts: list[Draft] = [root -->][?:Draft];
    if len(drafts) == 0 { return ""; }
    return drafts[0].text;
}
