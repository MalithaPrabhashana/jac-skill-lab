node Entry {
    has title: str = "",
        content: str = "",
        created_at: int = 0;
}

def:protect add_entry(content: str, created_at: int) -> Entry {
    return root ++> Entry(content=content, created_at=created_at);
}

def:protect list_entries -> list[Entry] {
    return sorted([root -->][?:Entry], key=lambda (e: Entry) -> int { return -e.created_at; });
}

def:protect get_entry(entry_id: str) -> Entry | None {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            return e;
        }
    }
    return None;
}

def:protect update_entry(entry_id: str, title: str, content: str) -> bool {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            e.title = title;
            e.content = content;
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
