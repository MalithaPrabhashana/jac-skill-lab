impl terms_of(text: str) -> list[str] {
    words = re.findall(r"[a-z0-9]+", text.lower());
    out: list[str] = [];
    for w in words {
        if len(w) < 3 or w in STOP {
            continue;
        }
        stem = w[:-1] if w.endswith("s") and len(w) > 4 else w;
        if stem not in out {
            out.append(stem);
        }
    }
    return out;
}

impl passages_of(n: Note) -> list[Passage] {
    parts = [p.strip() for p in re.split(r"\n\s*\n", n.text) if p.strip() != ""];
    found: list[Passage] = [];
    buf = "";
    order = 0;
    for p in parts {
        if len(buf) + len(p) > 1100 and buf != "" {
            found.append(Passage(note_id=n.id, title=n.title, text=buf, order=order));
            order += 1;
            buf = "";
        }
        buf = (buf + "\n\n" + p) if buf != "" else p;
        while len(buf) > 1600 {
            found.append(Passage(note_id=n.id, title=n.title, text=buf[:1400], order=order));
            order += 1;
            buf = buf[1400:];
        }
    }
    if buf != "" {
        found.append(Passage(note_id=n.id, title=n.title, text=buf, order=order));
    }
    return found;
}

impl score_text(text: str, terms: list[str]) -> float {
    if len(terms) == 0 {
        return 0.0;
    }
    have = terms_of(text);
    hits = 0.0;
    for t in terms {
        if t in have {
            hits += 2.0;
        } else {
            for h in have {
                if len(t) >= 5 and h.startswith(t[:5]) {
                    hits += 1.0;
                    break;
                }
            }
        }
    }
    return hits;
}

impl retrieve(c: Course, question: str, context: str) -> list[Passage] {
    terms = terms_of(question);
    extra = [t for t in terms_of(context) if t not in terms][:12];
    every: list[Passage] = [];
    for n in course_notes(c) {
        if n.status == "ready" or n.text.strip() != "" {
            every = every + passages_of(n);
        }
    }
    for p in every {
        p.score = score_text(p.text, terms) + 0.5 * score_text(p.text, extra);
    }
    ranked = sorted(
        [p for p in every if p.score > 0], key=lambda (p: Passage) -> float { -p.score }
    );
    picked = ranked[:6];
    if len(picked) == 0 {
        seen: list[str] = [];
        for p in every {
            if p.note_id not in seen and len(seen) < 4 {
                seen.append(p.note_id);
                picked.append(p);
            }
        }
    }
    return picked;
}

impl relevant_concepts(c: Course, question: str) -> list[ConceptBrief] {
    terms = terms_of(question);
    ks = course_concepts(c);
    scored = sorted(
        ks, key=lambda (k: Concept) -> float { -score_text(k.name + " " + k.definition, terms) }
    );
    return [ConceptBrief(name=k.name, definition=k.definition) for k in scored[:25]];
}

impl chat_history(course_id: str) -> list[ChatEntry] {
    c = find_course(course_id);
    return course_chat(c).entries;
}

impl clear_chat(course_id: str) -> bool {
    c = find_course(course_id);
    course_chat(c).entries = [];
    return True;
}

impl ask_tutor(course_id: str, message: str, retry: bool = False) -> Iterator[ChatPiece] {
    c = find_course(course_id);
    chat = course_chat(c);
    question = message.strip()[:4000];
    if question == "" {
        yield ChatPiece(kind="error", text="Type a question first.");
        return;
    }
    before = chat.entries;
    last_is_same = len(before) > 0 and before[-1].role == "user" and before[-1].text == question;
    if retry and last_is_same {
        before = before[:-1];
    } else {
        chat.entries = before + [ChatEntry(role="user", text=question, at=now())];
    }
    commit();
    log_activity();
    recent = [Turn(role=e.role, text=e.text[:1500]) for e in before[-6:] if not e.failed];
    context = " ".join([e.text for e in before[-2:] if e.role == "user"]);
    passages = retrieve(c, question, context);
    if len(passages) == 0 {
        answer = "Your notes for this course don't have any readable text yet, so I can't answer "
            "from them. Upload your lecture notes in the Notes tab and ask again.";
        yield ChatPiece(kind="text", text=answer);
        chat.entries = chat.entries + [ChatEntry(role="assistant", text=answer, at=now())];
        yield ChatPiece(kind="done");
        return;
    }
    labels: dict[str, str] = {};
    sources: list[NoteRef] = [];
    for p in passages {
        if p.note_id not in labels {
            labels[p.note_id] = "N" + str(len(labels) + 1);
            ref = NoteRef(id=p.note_id, title=p.title, label=labels[p.note_id]);
            sources.append(ref);
            yield ChatPiece(kind="source", ref=ref);
        }
    }
    excerpts = [
        Excerpt(label=labels[p.note_id], note=p.title, text=p.text)
        for p in sorted(
            passages, key=lambda (p: Passage) -> str { labels[p.note_id] + str(1000 + p.order) }
        )
    ];
    answer = "";
    try {
        for event in tutor_answer(question, excerpts, relevant_concepts(c, question), recent) {
            if event.kind == ByEventKind.TEXT {
                answer = answer + event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
    } except ByError as e {
        yield ChatPiece(kind="error", text="The tutor could not answer: " + explain(e));
        return;
    }
    if answer.strip() == "" {
        yield ChatPiece(kind="error", text="The tutor gave an empty answer. Please try again.");
        return;
    }
    used = re.findall(r"\[(N\d+)\]", answer);
    cited = [s for s in sources if s.label in used];
    for s in cited {
        yield ChatPiece(kind="cite", ref=s);
    }
    chat.entries = chat.entries + [
        ChatEntry(role="assistant", text=answer, at=now(), citations=cited, sources=sources),
    ];
    yield ChatPiece(kind="done");
}
