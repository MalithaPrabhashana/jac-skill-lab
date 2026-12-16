impl course_chat(c: Course) -> Chat {
    found = [c ->:HasChat:->];
    if len(found) > 0 {
        return found[0];
    }
    made = Chat(uid=new_id());
    c +>:HasChat:+> made;
    return made;
}

impl words_of(text: str) -> set[str] {
    stop = {
        "the",
        "and",
        "for",
        "are",
        "but",
        "not",
        "you",
        "your",
        "with",
        "that",
        "this",
        "what",
        "which",
        "how",
        "why",
        "does",
        "did",
        "was",
        "were",
        "has",
        "have",
        "had",
        "can",
        "could",
        "would",
        "should",
        "about",
        "from",
        "into",
        "they",
        "them",
        "their",
        "there",
        "then",
        "than",
        "when",
        "where",
        "who",
        "whom",
        "its",
        "it's",
        "also",
        "more",
        "most",
        "some",
        "any",
        "all",
        "each",
        "explain",
        "tell",
        "describe",
        "difference",
        "between",
        "please",
        "mean",
        "means",
        "notes",
    };
    out: set[str] = set();
    for w in re.findall(r"[a-z0-9+]+", text.lower()) {
        if len(w) > 2 and w not in stop {
            out.add(w);
            if len(w) > 4 and w.endswith("s") {
                out.add(w[:-1]);
            }
        }
    }
    return out;
}

impl gather_sources(c: Course, question: str) -> tuple[str, list[NoteRef]] {
    asked = words_of(question);
    scored: list[tuple[float, int, str, Note]] = [];
    order = 0;
    for n in sorted([c ->:HasNote:->], key=lambda (x: Note) -> float { x.created }) {
        if n.text == "" {
            continue;
        }
        for piece in chunks_of(n.text, 1600) {
            have = words_of(piece + " " + n.title);
            hits = len(asked & have);
            score = float(hits) + (0.5 if hits > 0 and len(piece) > 200 else 0.0);
            scored.append((score, order, piece, n));
            order += 1;
        }
    }
    best = sorted(
        scored, key=lambda (t: tuple[float, int, str, Note]) -> tuple[float, int] { (-t[0], t[1]) }
    );
    chosen = [t for t in best if t[0] > 0.0][:6];
    if len(chosen) == 0 {
        chosen = best[:3];
    }
    chosen = sorted(chosen, key=lambda (t: tuple[float, int, str, Note]) -> int { t[1] });
    blocks: list[str] = [];
    refs: list[NoteRef] = [];
    for (i, t) in enumerate(chosen) {
        blocks.append(f"[{i + 1}] From the note \"{t[3].title}\":\n{t[2].strip()}");
        refs.append(NoteRef(id=t[3].uid, title=t[3].title));
    }
    return ("\n\n".join(blocks), refs);
}

impl cited(text: str, refs: list[NoteRef]) -> list[NoteRef] {
    out: list[NoteRef] = [];
    seen: list[str] = [];
    for m in re.findall(r"\[(\d+)\]", text) {
        i = int(m) - 1;
        if i >= 0 and i < len(refs) and refs[i].id not in seen {
            seen.append(refs[i].id);
            out.append(refs[i]);
        }
    }
    return out;
}

impl past_messages(turns: list[ChatTurn]) -> list[Message] {
    usable = [t for t in turns if t.error == "" and t.text != ""][-8:];
    while len(usable) > 0 and usable[0].role != "user" {
        usable = usable[1:];
    }
    return [
        Message(role=t.role, parts=[Part(kind=PartKind.TEXT, text=t.text[:2500])])
        for t in usable
    ];
}

impl tutor_state(course_id: str) -> TutorState {
    c = find_course(course_id);
    chat = [c ->:HasChat:->];
    turns = chat[0].turns if len(chat) > 0 else [];
    concepts = sorted(
        course_concepts(c), key=lambda (k: Concept) -> tuple[float, str] { (k.mastery, k.name) }
    );
    tips: list[str] = [];
    if len(concepts) > 0 {
        tips.append(f"Explain {concepts[0].name} in simple terms.");
    }
    if len(concepts) > 2 {
        tips.append(f"How are {concepts[1].name} and {concepts[2].name} related?");
    }
    tips.append("Summarize the main ideas of my notes.");
    tips.append("What should I focus on before the exam?");
    return TutorState(
        turns=turns,
        suggestions=tips,
        note_count=len([n for n in [c ->:HasNote:->] if n.text != ""]),
    );
}

impl ask_tutor(course_id: str, question: str, retry: bool = False) -> Iterator[ChatPiece] {
    c = find_course(course_id);
    chat = course_chat(c);
    text = question.strip()[:2000];
    if retry {
        kept = list(chat.turns);
        while len(kept) > 0 and kept[-1].role == "assistant" and kept[-1].error != "" {
            kept = kept[:-1];
        }
        if len(kept) > 0 and kept[-1].role == "user" {
            text = kept[-1].text;
            kept = kept[:-1];
        }
        chat.turns = kept;
    }
    if text == "" {
        yield ChatPiece(kind="error", text="Type a question first.");
        return;
    }
    history = past_messages(chat.turns);
    asked = ChatTurn(id=new_id(), role="user", text=text, created=now());
    chat.turns = chat.turns + [asked];
    commit();
    yield ChatPiece(kind="start", turn=asked);
    (sources, refs) = gather_sources(c, text);
    if sources == "" {
        reply = ChatTurn(
            id=new_id(),
            role="assistant",
            text="Your notes for this course don't have any readable text yet, so I can't answer "
                "from them. Upload or process some notes in the Notes tab first.",
            created=now(),
            grounded=False,
        );
        chat.turns = chat.turns + [reply];
        commit();
        yield ChatPiece(kind="done", turn=reply);
        return;
    }
    background = "\n".join([f"- {k.name}: {k.definition[:160]}" for k in course_concepts(c)][:80]);
    answer = "";
    finished = False;
    try {
        for event in tutor(text, sources, background, history) {
            if event.kind == ByEventKind.TEXT {
                answer = answer + event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
        finished = True;
    } except ByError as e {
        failed = ChatTurn(
            id=new_id(),
            role="assistant",
            text=answer,
            created=now(),
            error="The tutor could not answer right now. " + ai_reason(e),
        );
        chat.turns = chat.turns + [failed];
        commit();
        yield ChatPiece(kind="error", text=failed.error, turn=failed);
        return;
    } finally {
        if not finished and answer != "" {
            partial = ChatTurn(
                id=new_id(),
                role="assistant",
                text=answer + " …",
                created=now(),
                citations=cited(answer, refs),
                error="",
            );
            if chat.turns[-1].role == "user" {
                chat.turns = chat.turns + [partial];
            }
        }
    }
    used = cited(answer, refs);
    if answer.strip().replace("’", "'").lower().startswith("your notes don't cover") {
        used = [];
    }
    reply = ChatTurn(
        id=new_id(),
        role="assistant",
        text=answer.strip(),
        created=now(),
        citations=used,
        grounded=len(used) > 0,
    );
    chat.turns = chat.turns + [reply];
    commit();
    yield ChatPiece(kind="done", turn=reply);
}

impl clear_chat(course_id: str) -> Outcome {
    c = find_course(course_id);
    for chat in [c ->:HasChat:->] {
        chat.turns = [];
    }
    return Outcome(ok=True);
}
