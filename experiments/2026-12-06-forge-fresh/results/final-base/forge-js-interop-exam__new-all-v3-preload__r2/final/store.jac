node Entry {
    has text: str,
        created_at: int;
}

node Draft {
    has text: str;
}

def:protect set_draft(text: str) -> Draft | None {
    drafts: list[Draft] = [root -->][?:Draft];
    if len(drafts) > 0 {
        del [root -->][?:Draft];
    }
    draft = Draft(text=text);
    root ++> draft;
    return draft;
}

def:protect get_draft -> str | None {
    drafts: list[Draft] = [root -->][?:Draft];
    if len(drafts) > 0 {
        return drafts[0].text;
    }
    return None;
}

def:protect clear_draft -> bool {
    del [root -->][?:Draft];
    return True;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    note = Entry(text=text.strip(), created_at=0);
    root ++> note;
    return note;
}

def:protect list_entries -> list[Entry] {
    entries: list[Entry] = [root -->][?:Entry];
    entries.reverse();
    return entries;
}

def:protect delete_entry(entry_id: str) -> bool {
    for note in [root -->][?:Entry] {
        if jid(note) == entry_id {
            del note;
            return True;
        }
    }
    return False;
}
