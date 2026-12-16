impl words_of(text: str) -> list[str] {
    out: list[str] = [];
    for w in concept_key(text).split() {
        if len(w) > 3 and w not in STOP and w not in out {
            out.append(w);
        }
    }
    return out;
}

impl note_markers(course: Course) -> dict[str, Note] {
    marks: dict[str, Note] = {};
    for (i, n) in enumerate([x for x in course_notes(course) if x.text.strip() != ""]) {
        marks[f"N{i + 1}"] = n;
    }
    return marks;
}

impl relevant_sources(course: Course, query: str, budget: int) -> list[NoteSource] {
    marks = note_markers(course);
    total_chars = 0;
    for n in marks.values() {
        total_chars += len(n.text);
    }
    if total_chars <= budget {
        return [NoteSource(marker=m, title=n.title, excerpt=n.text) for (m, n) in marks.items()];
    }
    keys = words_of(query);
    scored: list[tuple[float, str, int, str]] = [];
    for (m, n) in marks.items() {
        pieces: list[str] = [];
        current = "";
        for line in n.text.split("\n") {
            current = current + line + "\n";
            if len(current) > 700 {
                pieces.append(current);
                current = "";
            }
        }
        if current.strip() != "" {
            pieces.append(current);
        }
        title_hit = len([k for k in keys if k in n.title.lower()]);
        for (i, p) in enumerate(pieces) {
            low = p.lower();
            hits = 0.0;
            for k in keys {
                hits += low.count(k);
            }
            scored.append((hits + title_hit * 0.5 + (0.2 if i == 0 else 0.0), m, i, p));
        }
    }
    ranked = sorted(scored, key=lambda (s: tuple[float, str, int, str]) -> float { -s[0] });
    chosen: dict[str, list[tuple[int, str]]] = {};
    used = 0;
    for s in ranked {
        if used + len(s[3]) > budget {
            continue;
        }
        used += len(s[3]);
        if s[1] not in chosen {
            chosen[s[1]] = [];
        }
        chosen[s[1]].append((s[2], s[3]));
    }
    out: list[NoteSource] = [];
    for (m, n) in marks.items() {
        if m in chosen {
            parts = sorted(chosen[m], key=lambda (x: tuple[int, str]) -> int { x[0] });
            out.append(
                NoteSource(marker=m, title=n.title, excerpt="\n…\n".join([x[1] for x in parts]))
            );
        }
    }
    return out;
}

impl turn_of(msg: ChatMsg) -> ChatTurn {
    return ChatTurn(
        id=jid(msg), role=msg.role, text=msg.text, citations=msg.cites, created=msg.created
    );
}

impl course_messages(course: Course) -> list[ChatMsg] {
    return sorted([course ->:HasMsg:->], key=lambda (m: ChatMsg) -> float { m.created });
}

impl chat_history(course_id: str) -> list[ChatTurn] {
    course = my_course(course_id);
    return [turn_of(m) for m in course_messages(course)];
}

impl clear_chat(course_id: str) -> bool {
    course = my_course(course_id);
    for m in [course ->:HasMsg:->] {
        remove(m);
    }
    return True;
}

impl ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece] {
    course = my_course(course_id);
    q = question.strip()[:4000];
    if q == "" {
        yield ChatPiece(kind="error", text="Type a question first.");
        return;
    }
    earlier = course_messages(course)[-8:];
    asked = ChatMsg(role="user", text=q, created=now());
    course +>:HasMsg:+> asked;
    record_activity();
    commit();
    yield ChatPiece(kind="start", turn_id=jid(asked));
    marks = note_markers(course);
    if len(marks) == 0 {
        text = "You haven't added any notes to this course yet, so I have nothing to answer from. "
            "Upload your lecture notes in the Notes tab and ask me again.";
        reply = ChatMsg(role="assistant", text=text, created=now());
        course +>:HasMsg:+> reply;
        yield ChatPiece(kind="text", text=text);
        yield ChatPiece(kind="done", turn_id=jid(reply));
        return;
    }
    query = q;
    last_user = [m for m in earlier if m.role == "user"];
    if len(last_user) > 0 {
        query = q + " " + last_user[-1].text;
    }
    sources = relevant_sources(course, query, 40000);
    concepts = [
        ConceptBrief(name=c.name, definition=c.definition[:160])
        for c in course_concepts(course)
    ][:150];
    lines = [ChatLine(role=m.role, text=m.text[:1500]) for m in earlier];
    answer = "";
    try {
        for event in tutor_reply(q, sources, concepts, lines) {
            if event.kind == ByEventKind.TEXT and event.text != "" {
                answer += event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
    } except ByError as e {
        course del ->:HasMsg:-> asked;
        yield ChatPiece(
            kind="error", text=f"The tutor couldn't answer: {ai_problem(e)}. Please try again."
        );
        return;
    }
    if answer.strip() == "" {
        course del ->:HasMsg:-> asked;
        yield ChatPiece(kind="error", text="The tutor returned an empty answer. Please try again.");
        return;
    }
    cites: list[Citation] = [];
    for (m, n) in marks.items() {
        if f"[{m}]" in answer or f"{m}," in answer or f", {m}]" in answer {
            cites.append(Citation(marker=m, note_id=jid(n), title=n.title));
        }
    }
    reply = ChatMsg(role="assistant", text=answer, created=now(), cites=cites);
    course +>:HasMsg:+> reply;
    yield ChatPiece(kind="done", citations=cites, turn_id=jid(reply));
}
