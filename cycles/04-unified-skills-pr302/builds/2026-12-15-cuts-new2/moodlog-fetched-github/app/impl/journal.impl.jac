impl now_text -> str {
    return datetime.now(timezone.utc).isoformat();
}

impl view_of(e: Entry) -> EntryView {
    return EntryView(id=e.eid, day=e.day, mood=e.mood, tags=list(e.tags), note=e.note);
}

impl mine -> list[Entry] {
    return [root --> [?:Entry]];
}

impl newest_first(entries: list[Entry]) -> list[Entry] {
    return sorted(entries, key=lambda (e: Entry) -> str { e.day + "|" + e.made }, reverse=True);
}

impl find_mine(id: str) -> Entry | None {
    for e in mine() {
        if e.eid == id {
            return e;
        }
    }
    return None;
}

impl clean_day(day: str) -> str {
    text = day.strip();
    try {
        d = date.fromisoformat(text);
    } except ValueError {
        raise RemoteRejected(detail="Pick a date for the entry.");
    }
    if d.year < 1900 or d.year > 2200 {
        raise RemoteRejected(detail="That date is out of range.");
    }
    return d.isoformat();
}

impl clean_mood(mood: int) -> int {
    if mood < 1 or mood > 5 {
        raise RemoteRejected(detail="Choose a mood from 1 to 5.");
    }
    return mood;
}

impl clean_tags(tags: list[str]) -> list[str] {
    kept: list[str] = [];
    for t in tags {
        word = t.strip().lstrip("#").strip().lower();
        if word == "" or word in kept {
            continue;
        }
        if len(word) > 30 {
            raise RemoteRejected(detail=f"The tag '{word[:30]}…' is longer than 30 characters.");
        }
        kept.append(word);
    }
    if len(kept) > 12 {
        raise RemoteRejected(detail="An entry takes 12 tags at most.");
    }
    return kept;
}

impl clean_note(note: str) -> str {
    if len(note) > 20000 {
        raise RemoteRejected(detail="The note is longer than 20,000 characters.");
    }
    return note;
}

impl day_taken(day: str, other_than: str) -> bool {
    for e in mine() {
        if e.day == day and e.eid != other_than {
            return True;
        }
    }
    return False;
}

impl list_entries(tag: str = "") -> list[EntryView] {
    want = tag.strip().lstrip("#").lower();
    found = [e for e in mine() if want == "" or want in e.tags];
    return [view_of(e) for e in newest_first(found)];
}

impl get_entry(id: str) -> EntryView | None {
    e = find_mine(id);
    if e is None {
        return None;
    }
    return view_of(e);
}

impl entry_days -> list[DayMood] {
    return [
        DayMood(id=e.eid, day=e.day, mood=e.mood, tags=list(e.tags))
        for e in newest_first(mine())
    ];
}

impl all_tags -> list[str] {
    seen: set[str] = set();
    for e in mine() {
        for t in e.tags {
            seen.add(t);
        }
    }
    return sorted(seen);
}

impl add_entry(day: str, mood: int, tags: list[str], note: str) -> EntryView {
    d = clean_day(day);
    m = clean_mood(mood);
    ts = clean_tags(tags);
    n = clean_note(note);
    with writing {
        if day_taken(d, "") {
            raise RemoteRejected(
                detail=f"You already have an entry for {d}. Open it from the list to edit it."
            );
        }
        stamp = now_text();
        e = Entry(eid=str(uuid.uuid4()), day=d, mood=m, tags=ts, note=n, made=stamp, changed=stamp);
        root ++> e;
    }
    return view_of(e);
}

impl update_entry(id: str, day: str, mood: int, tags: list[str], note: str) -> EntryView {
    d = clean_day(day);
    m = clean_mood(mood);
    ts = clean_tags(tags);
    n = clean_note(note);
    with writing {
        e = find_mine(id);
        if e is None {
            raise RemoteRejected(detail="That entry is not in your journal any more.");
        }
        if day_taken(d, id) {
            raise RemoteRejected(detail=f"You already have another entry for {d}.");
        }
        e.day = d;
        e.mood = m;
        e.tags = ts;
        e.note = n;
        e.changed = now_text();
    }
    return view_of(e);
}

impl delete_entry(id: str) -> bool {
    with writing {
        e = find_mine(id);
        if e is None {
            return False;
        }
        root del --> e;
    }
    return True;
}
