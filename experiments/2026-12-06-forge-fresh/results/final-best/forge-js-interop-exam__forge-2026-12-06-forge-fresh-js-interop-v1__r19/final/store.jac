node Entry {
    has text: str;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    e = Entry(text=text.strip());
    return root ++> e;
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
