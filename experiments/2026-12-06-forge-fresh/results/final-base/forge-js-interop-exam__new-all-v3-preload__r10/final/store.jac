node Entry {
    has content: str;
    has created_at: int = 0;
}

def:protect add_entry(content: str) -> Entry | None {
    if not content.strip() { return None; }
    return root ++> Entry(content=content.strip());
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

def:protect update_entry(entry_id: str, content: str) -> bool {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            e.content = content.strip();
            return True;
        }
    }
    return False;
}
