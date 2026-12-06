"""Journal entries on the user's root: just a block of text."""

node Entry {
    has text: str;
}

obj EntrySummary {
    has id: str = "",
        text: str = "";
}

def:protect add_entry(text: str) -> EntrySummary | None {
    clean = text.strip();
    if clean == "" {
        return None;
    }
    made = root ++> Entry(text=clean);
    return EntrySummary(id=jid(made), text=clean);
}

def:protect list_entries -> list[EntrySummary] {
    return [EntrySummary(id=jid(e), text=e.text) for e in [root -->][?:Entry]];
}
