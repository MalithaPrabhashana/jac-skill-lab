node Entry {
    has text: str,
        created_at: int,
        title: str = "";
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    import os;
    ts = int(os.popen("date +%s").read().strip());
    return root ++> Entry(text=text.strip(), created_at=ts);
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

walker:protect RecentEntries {
    has reports: list[Entry] = [];

    can start with Root entry { visit [-->][?:Entry]; }
    can each with Entry entry { report here; }
}
