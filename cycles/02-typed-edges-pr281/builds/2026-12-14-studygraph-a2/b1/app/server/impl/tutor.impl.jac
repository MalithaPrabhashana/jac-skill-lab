impl tokens(text: str) -> list[str] {
    out: list[str] = [];
    for w in re.split(r"[^a-z0-9]+", text.lower()) {
        if len(w) > 2 and w not in STOP {
            out.append(w[:-1] if len(w) > 4 and w.endswith("s") and not w.endswith("ss") else w);
        }
    }
    return out;
}

impl chunk_notes(c: Course) -> list[Chunk] {
    out: list[Chunk] = [];
    for n in notes_of(c) {
        if n.text == "" {
            continue;
        }
        current = "";
        for para in re.split(r"\n\s*\n", n.text) {
            p = para.strip();
            if p == "" {
                continue;
            }
            if len(current) + len(p) > 900 and current != "" {
                out.append(Chunk(title=n.title, text=current));
                current = "";
            }
            current = (current + "\n\n" + p) if current != "" else p;
        }
        if current != "" {
            out.append(Chunk(title=n.title, text=current));
        }
    }
    return out;
}

impl retrieve(c: Course, question: str, previous: str) -> list[Chunk] {
    chunks = chunk_notes(c);
    if len(chunks) == 0 {
        return [];
    }
    words = tokens(question);
    earlier = tokens(previous);
    df: dict[str, int] = {};
    bags: list[set[str]] = [];
    for ch in chunks {
        bag = set(tokens(ch.title + " " + ch.text));
        bags.append(bag);
        for w in bag {
            df[w] = df.get(w, 0) + 1;
        }
    }
    total = len(chunks);
    for (i, ch) in enumerate(chunks) {
        s = 0.0;
        for w in set(words) {
            if w in bags[i] {
                s += 1.0 + math.log((total + 1) / (df.get(w, 0) + 0.5));
            }
        }
        for w in set(earlier) {
            if w in bags[i] {
                s += 0.3 * (1.0 + math.log((total + 1) / (df.get(w, 0) + 0.5)));
            }
        }
        if question.lower().strip() != "" and ch.title.lower() in question.lower() {
            s += 2.0;
        }
        ch.score = s;
    }
    ranked = sorted(
        [ch for ch in chunks if ch.score > 0], key=lambda (ch: Chunk) -> float { -ch.score }
    );
    picked = ranked[:6];
    if len(picked) == 0 {
        seen: set[str] = set();
        for ch in chunks {
            if ch.title not in seen and len(picked) < 4 {
                seen.add(ch.title);
                picked.append(ch);
            }
        }
    }
    return picked;
}

impl concept_lines(c: Course, question: str) -> str {
    words = set(tokens(question));
    lines: list[str] = [];
    for x in concepts_of(c) {
        if len(words & set(tokens(x.name))) > 0 {
            lines.append(f"- {x.name}: {x.definition}");
        }
    }
    if len(lines) == 0 {
        lines = [f"- {x.name}" for x in concepts_of(c)][:40];
    }
    return "\n".join(lines[:15]);
}

impl cited(answer: str, titles: list[str]) -> list[str] {
    low = answer.lower();
    out: list[str] = [];
    for t in titles {
        if ("[note: " + t.lower() + "]") in low and t not in out {
            out.append(t);
        }
    }
    return out;
}

impl chat_history(course_id: str) -> list[ChatEntry] {
    c = owned_course(course_id);
    for log in [c --> [?:ChatLog]] {
        return log.entries;
    }
    return [];
}

impl tutor_starters(course_id: str) -> list[str] {
    c = owned_course(course_id);
    found = sorted(concepts_of(c), key=lambda (x: Concept) -> float { x.mastery });
    out: list[str] = [];
    if len(found) > 0 {
        out.append(f"Explain {found[0].name} in simple terms.");
    }
    if len(found) > 2 {
        out.append(f"How are {found[1].name} and {found[2].name} related?");
    }
    ns = notes_of(c);
    if len(ns) > 0 {
        out.append(f"Summarise my notes on “{ns[0].title}”.");
    }
    out.append("What should I focus on before my exam?");
    return out;
}

impl clear_chat(course_id: str) -> bool {
    c = owned_course(course_id);
    log = chat_of(c);
    log.entries = [];
    log.history = [];
    return True;
}

impl ask_tutor(course_id: str, message: str, retry: bool = False) -> Iterator[ChatPiece] {
    c = owned_course(course_id);
    log = chat_of(c);
    question = message.strip()[:2000];
    if question == "" {
        yield ChatPiece(kind="error", text="Type a question first.");
        return;
    }
    entries = list(log.entries);
    if retry and len(entries) > 0 and entries[-1].role == "assistant" and entries[-1].failed {
        entries = entries[:-1];
        if len(entries) > 0 and entries[-1].role == "user" {
            entries = entries[:-1];
        }
    }
    previous = "";
    for e in entries {
        if e.role == "user" {
            previous = e.text;
        }
    }
    entries.append(ChatEntry(role="user", text=question, ts=now()));
    log.entries = entries;
    commit();
    if len(notes_of(c)) == 0 {
        text = "You have no notes in this course yet, so I have nothing to answer from. Upload "
            "your lecture notes in the Notes tab and ask again.";
        log.entries = log.entries + [ChatEntry(role="assistant", text=text, ts=now())];
        yield ChatPiece(kind="text", text=text);
        yield ChatPiece(kind="done");
        return;
    }
    chunks = retrieve(c, question, previous);
    titles: list[str] = [];
    parts: list[str] = [];
    for (i, ch) in enumerate(chunks) {
        if ch.title not in titles {
            titles.append(ch.title);
        }
        parts.append(f"[Source {i + 1}] Note title: {ch.title}\n{ch.text}");
    }
    sources = "\n\n---\n\n".join(parts);
    hist = latest_turns(log.history, 16000);
    answer = "";
    finished = False;
    try {
        for event in tutor_reply(question, sources, concept_lines(c, question), hist) {
            if event.kind == ByEventKind.TEXT {
                answer += event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
        finished = True;
        refs = cited(answer, titles);
        log.entries = log.entries + [
            ChatEntry(role="assistant", text=answer, citations=refs, ts=now()),
        ];
        log.history = hist;
        yield ChatPiece(kind="done", citations=refs);
    } except ByError as err {
        finished = True;
        why = ai_failure(err, "answer");
        log.entries = log.entries + [ChatEntry(role="assistant", text=why, ts=now(), failed=True)];
        yield ChatPiece(kind="error", text=why);
    } finally {
        if not finished and answer != "" {
            log.entries = log.entries + [
                ChatEntry(
                    role="assistant",
                    text=answer + " …(interrupted)",
                    citations=cited(answer, titles),
                    ts=now(),
                ),
            ];
        }
    }
}
