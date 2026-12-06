import os;

node Entry {
    has text: str,
        created_at: int;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    ts: int = int(os.time());
    return root ++> Entry(text=text.strip(), created_at=ts);
}

walker:protect ListEntries {
    has reports: list[Entry] = [];

    can start with Root entry { visit [-->][?:Entry]; }
    can each with Entry entry { report here; }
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
