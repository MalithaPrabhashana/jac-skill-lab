impl clean_tags(tags: list[str]) -> list[str] {
    out: list[str] = [];
    for t in tags {
        name = t.strip().lstrip("#").strip().lower();
        name = re.sub(r"\s+", "-", name);
        if name != "" and name not in out {
            out.append(name[:32]);
        }
    }
    return out[:12];
}

impl check_fields(day: str, mood: int, note: str) {
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", day) {
        raise RemoteRejected(detail="Pick a date for the entry.");
    }
    try {
        date.fromisoformat(day);
    } except ValueError {
        raise RemoteRejected(detail=f"{day} is not a real date.");
    }
    if mood < 1 or mood > 5 {
        raise RemoteRejected(detail="Mood must be between 1 and 5.");
    }
    if len(note) > 20000 {
        raise RemoteRejected(detail="The note is too long (20,000 characters at most).");
    }
}

impl view_of(e: Entry) -> EntryView {
    return EntryView(id=jid(e), date=e.date, mood=e.mood, tags=list(e.tags), note=e.note);
}

impl my_entries -> list[Entry] {
    return [root --> [?:Entry]];
}

impl find_mine(id: str) -> Entry | None {
    for e in my_entries() {
        if jid(e) == id {
            return e;
        }
    }
    return None;
}

impl taken_by(day: str, other_than: str) -> bool {
    for e in my_entries() {
        if e.date == day and jid(e) != other_than {
            return True;
        }
    }
    return False;
}

impl list_entries(tag: str = "") -> list[EntryView] {
    want = tag.strip().lstrip("#").lower();
    found = [view_of(e) for e in my_entries() if want == "" or want in e.tags];
    return sorted(found, key=lambda (v: EntryView) -> str { v.date }, reverse=True);
}

impl get_entry(id: str) -> EntryView | None {
    e = find_mine(id);
    if e is None {
        return None;
    }
    return view_of(e);
}

impl add_entry(day: str, mood: int, tags: list[str], note: str) -> EntryView {
    check_fields(day, mood, note);
    if taken_by(day, "") {
        raise RemoteRejected(detail=f"You already have an entry for {day}. Edit that one instead.");
    }
    e = root ++> Entry(date=day, mood=mood, tags=clean_tags(tags), note=note);
    return view_of(e);
}

impl update_entry(id: str, day: str, mood: int, tags: list[str], note: str) -> EntryView {
    e = find_mine(id);
    if e is None {
        raise RemoteRejected(detail="That entry does not exist.");
    }
    check_fields(day, mood, note);
    if taken_by(day, id) {
        raise RemoteRejected(detail=f"You already have another entry for {day}.");
    }
    e.date = day;
    e.mood = mood;
    e.tags = clean_tags(tags);
    e.note = note;
    return view_of(e);
}

impl delete_entry(id: str) -> bool {
    e = find_mine(id);
    if e is None {
        return False;
    }
    remove(e);
    return True;
}

impl all_tags -> list[str] {
    names: list[str] = [];
    for e in my_entries() {
        for t in e.tags {
            if t not in names {
                names.append(t);
            }
        }
    }
    return sorted(names);
}

impl entry_dates -> list[str] {
    return sorted([e.date for e in my_entries()]);
}
