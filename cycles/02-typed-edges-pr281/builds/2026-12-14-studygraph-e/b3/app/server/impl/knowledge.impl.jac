impl concept_key(name: str) -> str {
    words = norm_name(name).split();
    if len(words) == 0 {
        return "";
    }
    last = words[-1];
    if len(last) > 3
        and last.endswith("s")
        and not last.endswith("ss")
        and not last.endswith("us")
        and not last.endswith("is")
    {
        words[-1] = last[:-1];
    }
    return " ".join(words);
}

impl split_parts(text: str, size: int = 12000) -> list[str] {
    if len(text) <= size {
        return [text];
    }
    parts: list[str] = [];
    current = "";
    for para in text.split("\n\n") {
        if len(current) + len(para) + 2 > size and current != "" {
            parts.append(current);
            current = "";
        }
        while len(para) > size {
            parts.append(para[:size]);
            para = para[size:];
        }
        current = current + "\n\n" + para if current != "" else para;
    }
    if current.strip() != "" {
        parts.append(current);
    }
    return parts;
}

impl known_names(c: Course) -> list[str] {
    return [k.name for k in [c ->:HasConcept:->]][:300];
}

impl concepts_by_key(c: Course) -> dict[str, Concept] {
    found: dict[str, Concept] = {};
    for k in [c ->:HasConcept:->] {
        found[concept_key(k.name)] = k;
    }
    return found;
}

impl merge_found(c: Course, n: Note, found: list[FoundConcept], aliases: dict[str, str]) -> Merged {
    by_key = concepts_by_key(c);
    result = Merged();
    seen: set[str] = set();
    for f in found {
        name = " ".join(f.name.split())[:80];
        if name == "" {
            continue;
        }
        target: Concept | None = None;
        alias = aliases.get(name, "");
        if alias.strip() != "" {
            target = by_key.get(concept_key(alias));
        }
        if target is None {
            target = by_key.get(concept_key(name));
        }
        if target is None {
            made = c +>:HasConcept:+> Concept(
                name=name,
                definition=f.definition.strip(),
                difficulty=f.difficulty.name.lower(),
                due=today(),
                made=now_stamp(),
            );
            by_key[concept_key(name)] = made;
            result.added += 1;
            target = made;
        } elif jid(target) not in seen {
            result.merged += 1;
            if target.definition == "" {
                target.definition = f.definition.strip();
            }
        }
        if target is not None {
            tid = jid(target);
            if tid not in seen {
                seen.add(tid);
                result.names.append(target.name);
            }
            if len([x for x in [target ->:FromNote:->] if jid(x) == jid(n)]) == 0 {
                target +>:FromNote:+> n;
            }
        }
    }
    return result;
}

impl briefs(c: Course, focus: list[str], most: int = 150) -> list[Brief] {
    keys = {concept_key(f) for f in focus};
    ks = [c ->:HasConcept:->];
    first = [k for k in ks if concept_key(k.name) in keys];
    rest = [k for k in ks if concept_key(k.name) not in keys];
    return [Brief(name=k.name, definition=k.definition[:180]) for k in (first + rest)[:most]];
}

impl link_pairs(c: Course) -> set[str] {
    pairs: set[str] = set();
    for k in [c ->:HasConcept:->] {
        for t in [k ->:Link:->] {
            pairs.add(jid(k) + "|" + jid(t));
            pairs.add(jid(t) + "|" + jid(k));
        }
    }
    return pairs;
}

impl kind_word(kind: LinkKind) -> str {
    return kind.name.lower();
}

impl valid_links(c: Course, links: list[FoundLink]) -> list[LinkSuggestion] {
    by_key = concepts_by_key(c);
    pairs = link_pairs(c);
    kept: list[LinkSuggestion] = [];
    for l in links {
        a = by_key.get(concept_key(l.source));
        b = by_key.get(concept_key(l.target));
        if a is None or b is None {
            continue;
        }
        if jid(a) == jid(b) {
            continue;
        }
        pair = jid(a) + "|" + jid(b);
        if pair in pairs {
            continue;
        }
        pairs.add(pair);
        pairs.add(jid(b) + "|" + jid(a));
        kept.append(
            LinkSuggestion(
                source_id=jid(a),
                source=a.name,
                target_id=jid(b),
                target=b.name,
                kind=kind_word(l.kind),
                why=l.why.strip()[:200],
            ),
        );
    }
    return kept;
}

impl save_links(c: Course, links: list[FoundLink]) -> int {
    saved = 0;
    for s in valid_links(c, links) {
        a = find_concept(c, s.source_id);
        b = find_concept(c, s.target_id);
        a +>:Link(kind=s.kind, why=s.why):+> b;
        saved += 1;
    }
    return saved;
}

impl find_aliases(c: Course, found: list[FoundConcept]) -> dict[str, str] {
    by_key = concepts_by_key(c);
    if len(by_key) == 0 {
        return {};
    }
    unknown = [
        Brief(name=" ".join(f.name.split()), definition=f.definition)
        for f in found
        if concept_key(f.name) not in by_key
    ];
    if len(unknown) == 0 {
        return {};
    }
    known = [Brief(name=k.name, definition=k.definition[:240]) for k in by_key.values()];
    got = match_duplicates(unknown, known);
    aliases: dict[str, str] = {};
    for m in got.matches {
        if m.same_as.strip() != "" and concept_key(m.same_as) in by_key {
            aliases[" ".join(m.name.split())] = m.same_as;
        }
    }
    return aliases;
}

impl excerpt_for(k: Concept, most: int = 900) -> str {
    pieces: list[str] = [];
    needle = k.name.lower();
    first = needle.split("(")[0].strip();
    for n in [k ->:FromNote:->] {
        text = n.text;
        low = text.lower();
        at = low.find(needle);
        if at < 0 and first != "" {
            at = low.find(first);
        }
        if at < 0 {
            continue;
        }
        start = max(0, at - 300);
        pieces.append(text[start:start + 700].strip());
        if sum([len(p) for p in pieces]) > most {
            break;
        }
    }
    joined = "\n...\n".join(pieces);
    if joined == "" {
        joined = k.definition;
    }
    return joined[:most];
}
