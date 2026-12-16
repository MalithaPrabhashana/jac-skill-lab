impl now_iso -> str {
    return datetime.now(timezone.utc).isoformat(timespec="seconds");
}

impl today -> str {
    return datetime.now().date().isoformat();
}

impl my_courses -> list[Course] {
    found = [root --> [?:Course]];
    return sorted(found, key=lambda (c: Course) -> str { c.created });
}

impl my_course(id: str) -> Course {
    for c in [root --> [?:Course]] {
        if jid(c) == id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found. It may have been deleted.");
}

impl course_notes(c: Course) -> list[Note] {
    found = [c --> [?:Note]];
    return sorted(found, key=lambda (n: Note) -> str { n.created }, reverse=True);
}

impl my_note(c: Course, id: str) -> Note {
    for n in [c --> [?:Note]] {
        if jid(n) == id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note was not found. It may have been deleted.");
}

impl note_view(n: Note) -> NoteView {
    return NoteView(
        id=jid(n),
        title=n.title,
        kind=n.kind,
        created=n.created,
        status=n.status,
        stage=n.stage,
        progress=n.progress,
        error=n.error,
        chars=len(n.text),
        concepts=len([n <-:FoundIn:<-]),
    );
}

impl course_view(c: Course) -> CourseView {
    concepts = [c --> [?:Concept]];
    mastery = 0.0;
    if len(concepts) > 0 {
        mastery = sum([k.mastery for k in concepts]) / len(concepts);
    }
    return CourseView(
        id=jid(c),
        name=c.name,
        created=c.created,
        notes=len([c --> [?:Note]]),
        concepts=len(concepts),
        mastery=round(mastery, 3),
    );
}

impl concept_key(name: str) -> str {
    cleaned = "";
    for ch in name.lower() {
        if ch.isalnum() {
            cleaned += ch;
        } else {
            cleaned += " ";
        }
    }
    words = [w for w in cleaned.split() if w not in ["the", "a", "an"]];
    if len(words) == 0 {
        return "";
    }
    last = words[-1];
    if len(last) > 3
        and last.endswith("s")
        and not (last.endswith("ss") or last.endswith("us") or last.endswith("is"))
    {
        if last.endswith("ies") {
            last = last[:-3] + "y";
        } else {
            last = last[:-1];
        }
    }
    words[-1] = last;
    return " ".join(words);
}

impl course_concepts(c: Course) -> list[Concept] {
    found = [c --> [?:Concept]];
    return sorted(found, key=lambda (k: Concept) -> str { k.name.lower() });
}

impl my_concept(c: Course, id: str) -> Concept {
    for k in [c --> [?:Concept]] {
        if jid(k) == id {
            return k;
        }
    }
    raise RemoteRejected(detail="That concept was not found. It may have been merged or removed.");
}

impl find_concept(c: Course, name: str) -> Concept | None {
    key = concept_key(name);
    if key == "" {
        return None;
    }
    for k in [c --> [?:Concept]] {
        if k.key == key {
            return k;
        }
    }
    return None;
}

impl merge_concept(
    c: Course, source: Note, name: str, definition: str, difficulty: str, same_as: str
) -> Concept {
    found: Concept | None = None;
    if same_as.strip() != "" {
        found = find_concept(c, same_as);
    }
    if found is None {
        found = find_concept(c, name);
    }
    if found is None {
        made = Concept(
            name=" ".join(name.split())[:80],
            key=concept_key(name),
            definition=definition.strip(),
            difficulty=difficulty,
            created=now_iso(),
        );
        c ++> made;
        made +>:FoundIn:+> source;
        return made;
    }
    if found.definition.strip() == "" and definition.strip() != "" {
        found.definition = definition.strip();
    }
    if [found ->:FoundIn:->].count(source) == 0 {
        found +>:FoundIn:+> source;
    }
    return found;
}

impl link_concepts(a: Concept, b: Concept, kind: str, reason: str) -> bool {
    if a is b {
        return False;
    }
    if kind == "related_to" and [b ->:Relates:->].count(a) > 0 {
        return False;
    }
    if [b ->:Relates:kind == kind:->].count(a) > 0 {
        return False;
    }
    if [a ->:Relates:kind == kind:->].count(b) > 0 {
        return False;
    }
    a +>:Relates(kind=kind, reason=reason):+> b;
    return True;
}

impl unlink_concepts(a: Concept, b: Concept, kind: str) -> bool {
    if [a ->:Relates:kind == kind:->].count(b) == 0 {
        return False;
    }
    a del ->:Relates:kind == kind:-> b;
    return True;
}

impl link_by_name(c: Course, source: str, target: str, kind: str, reason: str) -> bool {
    a = find_concept(c, source);
    b = find_concept(c, target);
    if a is None or b is None {
        return False;
    }
    return link_concepts(a, b, kind, reason);
}

impl drop_orphans(c: Course) -> int {
    dropped = 0;
    for k in [c --> [?:Concept]] {
        if len([k ->:FoundIn:->]) == 0 {
            remove(k);
            dropped += 1;
        }
    }
    return dropped;
}

impl concept_node(k: Concept) -> ConceptNode {
    return ConceptNode(
        id=jid(k),
        name=k.name,
        definition=k.definition,
        difficulty=k.difficulty,
        mastery=round(k.mastery, 3),
        reviews=k.reviews,
        due=k.due,
        notes=[NoteRef(id=jid(n), title=n.title) for n in [k ->:FoundIn:->]],
    );
}

impl course_links(c: Course) -> list[ConceptLink] {
    links: list[ConceptLink] = [];
    for k in [c --> [?:Concept]] {
        for e in [edge k ->:Relates:->] {
            links.append(
                ConceptLink(source=jid(k), target=jid([e -->][0]), kind=e.kind, reason=e.reason)
            );
        }
    }
    return links;
}

impl course_graph(c: Course) -> ConceptGraph {
    return ConceptGraph(nodes=[concept_node(k) for k in course_concepts(c)], links=course_links(c));
}

impl link_lines(c: Course) -> list[str] {
    lines: list[str] = [];
    for k in [c --> [?:Concept]] {
        for e in [edge k ->:Relates:->] {
            target: Concept = [e -->][0];
            lines.append(f"{k.name} -> {e.kind} -> {target.name}");
        }
    }
    return lines;
}

impl days_from_today(days: int) -> str {
    return (datetime.now().date() + timedelta(days=days)).isoformat();
}

impl is_due(k: Concept) -> bool {
    return k.due == "" or k.due <= today();
}

impl review(k: Concept, score: float) {
    q = max(0.0, min(1.0, score));
    if k.reviews == 0 {
        k.mastery = q;
    } else {
        k.mastery = 0.6 * k.mastery + 0.4 * q;
    }
    k.reviews += 1;
    days = 1;
    if q >= 0.6 {
        k.streak += 1;
        if k.streak == 1 {
            days = 1;
        } elif k.streak == 2 {
            days = 3;
        } else {
            days = max(4, int(round(k.interval * k.ease)));
        }
        k.ease = min(3.0, max(1.3, k.ease + 0.15 * (q - 0.6) * 2.5 - 0.05));
    } else {
        k.streak = 0;
        days = 1;
        k.ease = max(1.3, k.ease - 0.2);
    }
    k.interval = float(days);
    k.due = days_from_today(days);
    k.last_score = q;
    k.last_review = now_iso();
}

impl concept_excerpt(k: Concept, most: int) -> str {
    words = [w for w in k.key.split() if len(w) > 2];
    picked: list[str] = [];
    total = 0;
    for n in [k ->:FoundIn:->] {
        text = n.text.replace("\n", " ");
        for sentence in text.split(". ") {
            low = sentence.lower();
            hit = False;
            for w in words {
                if w in low {
                    hit = True;
                }
            }
            if hit and total < most {
                picked.append(sentence.strip());
                total += len(sentence);
            }
        }
    }
    if len(picked) == 0 {
        for n in [k ->:FoundIn:->] {
            if total < most {
                picked.append(n.text[:most]);
                total += min(len(n.text), most);
            }
        }
    }
    return ". ".join(picked)[:most];
}

impl my_profile -> Profile {
    found = [root --> [?:Profile]];
    if len(found) > 0 {
        return found[0];
    }
    made = Profile();
    root ++> made;
    return made;
}

impl mark_active {
    p = my_profile();
    day = today();
    if day not in p.days {
        p.days = p.days + [day];
    }
}

impl local_day(iso: str) -> str {
    return datetime.fromisoformat(iso).astimezone().date().isoformat();
}
