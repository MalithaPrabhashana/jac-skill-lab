impl words_of(text: str) -> list[str] {
    out: list[str] = [];
    for w in re.findall(r"[a-z0-9]+", text.lower()) {
        if len(w) < 3 or w in STOPWORDS {
            continue;
        }
        if len(w) > 4 and w.endswith("s") and not w.endswith("ss") {
            w = w[:-1];
        }
        out.append(w);
    }
    return out;
}

impl retrieve(c: Course, query: str, most: int) -> tuple[list[Passage], dict[int, Note]] {
    numbers: dict[int, Note] = {};
    chunks: list[Chunk] = [];
    notes = sorted(
        [n for n in [c ->:HasNote:->] if n.text != ""], key=lambda (n: Note) -> float { n.created }
    );
    for (i, n) in enumerate(notes) {
        numbers[i + 1] = n;
        for part in chunk_text(n.text, 1400) {
            if part.strip() != "" {
                chunks.append(Chunk(number=i + 1, note=n.title, text=part.strip()));
            }
        }
    }
    terms = words_of(query);
    if len(terms) == 0 or len(chunks) == 0 {
        return ([], numbers);
    }
    docs: list[list[str]] = [words_of(ch.text + " " + ch.note) for ch in chunks];
    df: dict[str, int] = {};
    for d in docs {
        for t in set(d) {
            df[t] = df.get(t, 0) + 1;
        }
    }
    total = len(docs);
    for (i, ch) in enumerate(chunks) {
        counts: dict[str, int] = {};
        for t in docs[i] {
            counts[t] = counts.get(t, 0) + 1;
        }
        score = 0.0;
        for t in set(terms) {
            tf = counts.get(t, 0);
            if tf > 0 {
                idf = math.log(1.0 + total / df.get(t, 1));
                score += (1.0 + math.log(tf)) * idf;
            }
        }
        ch.score = score;
    }
    ranked = sorted(
        [ch for ch in chunks if ch.score > 0.0], key=lambda (ch: Chunk) -> float { -ch.score }
    );
    picked = ranked[:most];
    return ([Passage(number=ch.number, note=ch.note, text=ch.text) for ch in picked], numbers);
}

impl chat_history(course_id: str) -> list[ChatTurn] {
    c = find_course(course_id);
    found = [c ->:HasChat:->];
    if len(found) == 0 {
        return [];
    }
    return found[0].turns;
}

impl clear_chat(course_id: str) -> bool {
    c = find_course(course_id);
    log = chat_log(c);
    log.turns = [];
    return True;
}

impl ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece] {
    c = find_course(course_id);
    q = question.strip()[:2000];
    if q == "" {
        raise RemoteRejected(detail="Type a question first.");
    }
    log = chat_log(c);
    recent = log.turns[-6:];
    has_notes = len([n for n in [c ->:HasNote:->] if n.text != ""]) > 0;
    if not has_notes {
        answer = "I can only answer from your own notes, and this course doesn't have any "
            "processed notes yet. Upload your lecture notes in the Notes tab and ask me again.";
        log.turns = log.turns + [
            ChatTurn(role="user", text=q, created=iso(now())),
            ChatTurn(role="assistant", text=answer, created=iso(now())),
        ];
        yield ChatPiece(kind="text", text=answer);
        yield ChatPiece(kind="done", text=answer);
        return;
    }
    context = q;
    for t in recent[-2:] {
        context = context + " " + clip(t.text, 400);
    }
    (passages, numbers) = retrieve(c, q, 6);
    if len(passages) < 3 {
        (more, _) = retrieve(c, context, 6);
        for p in more {
            if len(passages) < 6 and not any(x.text == p.text for x in passages) {
                passages.append(p);
            }
        }
    }
    concepts = [k.name for k in course_concepts(c)][:80];
    dialogue = [DialogueTurn(role=t.role, text=clip(t.text, 800)) for t in recent];
    full = "";
    try {
        for event in tutor_answer(q, passages, concepts, dialogue) {
            if event.kind == ByEventKind.TEXT {
                full = full + event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
    } except ByError as e {
        yield ChatPiece(kind="error", text="The tutor couldn't answer right now: " + ai_error(e));
        return;
    }
    if full.strip() == "" {
        yield ChatPiece(kind="error", text="The tutor gave an empty answer. Please try again.");
        return;
    }
    cites: list[Citation] = [];
    for m in re.findall(r"\[(\d+)\]", full) {
        num = int(m);
        if num in numbers and not any(x.number == num for x in cites) {
            n = numbers[num];
            cites.append(Citation(number=num, id=jid(n), title=n.title));
        }
    }
    cites = sorted(cites, key=lambda (x: Citation) -> int { x.number });
    log.turns = log.turns + [
        ChatTurn(role="user", text=q, created=iso(now())),
        ChatTurn(role="assistant", text=full, citations=cites, created=iso(now())),
    ];
    mark_active_day();
    commit();
    yield ChatPiece(kind="done", text=full, citations=cites);
}
