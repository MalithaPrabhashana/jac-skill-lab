"""Journal entries on the user's own root."""

node Entry {
    has title: str,
        body: str;
}

obj EntrySummary {
    has id: str = "",
        title: str = "",
        body: str = "";
}

def:protect add_entry(title: str, body: str) -> EntrySummary | None {
    t = title.strip();
    b = body.strip();
    if t == "" or b == "" {
        return None;
    }
    made = root ++> Entry(title=t, body=b);
    return EntrySummary(id=jid(made), title=t, body=b);
}

def:protect list_entries -> list[EntrySummary] {
    return [EntrySummary(id=jid(n), title=n.title, body=n.body) for n in [root -->][?:Entry]];
}

def:protect delete_entry(entry_id: str) -> bool {
    for n in [root -->][?:Entry] {
        if jid(n) == entry_id {
            del n;
            return True;
        }
    }
    return False;
}
