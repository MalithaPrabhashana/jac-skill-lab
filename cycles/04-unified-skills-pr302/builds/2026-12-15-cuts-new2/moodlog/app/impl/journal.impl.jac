impl view_of(e: Entry) -> EntryView {
    return EntryView(
        id=jid(e),
        day=e.day,
        mood=e.mood,
        tags=sorted([t.name for t in [e ->:Tagged:->]]),
        note=e.note,
    );
}

impl find_entry(id: str) -> Entry {
    found = [e for e in [root --> [?:Entry]] if jid(e) == id];
    if not found {
        raise RemoteRejected(detail="that entry is not in your journal");
    }
    return found[0];
}

impl tag_named(called: str) -> Tag {
    found = [root --> [?:Tag, name == called]];
    if found {
        return found[0];
    }
    return root ++> Tag(name=called);
}

impl drop_unused_tags {
    for t in [root --> [?:Tag]] {
        if not [t <-:Tagged:<-] {
            del t;
        }
    }
}

impl set_tags(e: Entry, tags: list[str]) {
    for t in [e ->:Tagged:->] {
        e del ->:Tagged:-> t;
    }
    for name in clean_tags(tags) {
        e +>:Tagged:+> tag_named(name);
    }
    drop_unused_tags();
}

impl list_entries(tag: str = "") -> list[EntryView] {
    wanted = tag.strip().lower();
    entries: list[Entry] = [root --> [?:Entry]];
    if wanted != "" {
        entries = [];
        for t in [root --> [?:Tag, name == wanted]] {
            entries = [t <-:Tagged:<-];
        }
    }
    views = [view_of(e) for e in entries];
    return sorted(views, key=lambda (v: EntryView) -> str { v.day }, reverse=True);
}

impl get_entry(id: str) -> EntryView {
    return view_of(find_entry(id));
}

impl all_tags -> list[str] {
    return sorted([t.name for t in [root --> [?:Tag]]]);
}

impl save_entry(id: str, day: str, mood: int, tags: list[str], note: str) -> EntryView {
    problem = day_problem(day) or mood_problem(mood);
    if problem != "" {
        raise RemoteRejected(detail=problem);
    }
    on_day = day;
    clash = [e for e in [root --> [?:Entry, day == on_day]] if jid(e) != id];
    if clash {
        raise RemoteRejected(detail=f"you already have an entry for {day}: edit that one");
    }
    e: Entry = find_entry(id) if id != "" else root ++> Entry(day=day, mood=mood);
    e.day = day;
    e.mood = mood;
    e.note = note;
    set_tags(e, tags);
    return view_of(e);
}

impl delete_entry(id: str) -> bool {
    e = find_entry(id);
    del e;
    drop_unused_tags();
    return True;
}

impl entry_days -> dict[str, str] {
    return {e.day: jid(e) for e in [root --> [?:Entry]]};
}
