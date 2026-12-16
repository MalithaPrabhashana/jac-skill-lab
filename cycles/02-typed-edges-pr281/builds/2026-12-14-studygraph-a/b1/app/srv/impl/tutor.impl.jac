impl my_chat(c: Course) -> Chat {
    found = [c --> [?:Chat]];
    if len(found) > 0 {
        return found[0];
    }
    made = Chat();
    c ++> made;
    return made;
}

impl terms(text: str) -> list[str] {
    out: list[str] = [];
    for w in re.findall(r"[a-z0-9]+", text.lower()) {
        if len(w) > 2 and w not in STOP {
            if len(w) > 4 and w.endswith("s") and not w.endswith("ss") {
                w = w[:-1];
            }
            out.append(w);
        }
    }
    return out;
}

impl chunks_of(n: Note) -> list[str] {
    pieces: list[str] = [];
    current = "";
    for para in re.split(r"\n\s*\n", n.text) {
        p = para.strip();
        if p == "" {
            continue;
        }
        if len(current) + len(p) > 900 and current != "" {
            pieces.append(current);
            current = "";
        }
        current = (current + "\n" + p) if current != "" else p;
        while len(current) > 1400 {
            pieces.append(current[:1200]);
            current = current[1200:];
        }
    }
    if current != "" {
        pieces.append(current);
    }
    return pieces;
}

impl retrieve(c: Course, question: str, context: str) -> list[Excerpt] {
    wanted = terms(question + " " + context);
    pool: list[Excerpt] = [];
    for n in course_notes(c) {
        if n.status == "ready" or n.text != "" {
            for ch in chunks_of(n) {
                pool.append(Excerpt(note=n.title, text=ch));
            }
        }
    }
    if len(pool) == 0 or len(wanted) == 0 {
        return pool[:4];
    }
    df: dict[str, int] = {};
    toks: list[list[str]] = [];
    for ex in pool {
        t = terms(ex.text);
        toks.append(t);
        for w in set(t) {
            df[w] = df.get(w, 0) + 1;
        }
    }
    scored: list[tuple[float, int]] = [];
    for (i, t) in enumerate(toks) {
        score = 0.0;
        for w in set(wanted) {
            hits = t.count(w);
            if hits > 0 {
                idf = math.log(1.0 + len(pool) / (1.0 + df.get(w, 0)));
                score += (1.0 + math.log(hits)) * idf;
            }
        }
        if pool[i].note.lower() in question.lower() {
            score += 2.0;
        }
        scored.append((score, i));
    }
    ranked = sorted(scored, key=lambda (x: tuple[float, int]) -> float { -x[0] });
    best: list[Excerpt] = [];
    for (score, i) in ranked {
        if score <= 0.0 or len(best) >= 6 {
            break;
        }
        best.append(pool[i]);
    }
    return best;
}

impl related_concepts(c: Course, question: str) -> list[ConceptBrief] {
    wanted = set(terms(question));
    found: list[ConceptBrief] = [];
    for k in course_concepts(c) {
        name_terms = set(terms(k.name));
        if len(name_terms & wanted) > 0 or k.name.lower() in question.lower() {
            found.append(ConceptBrief(name=k.name, definition=k.definition));
        }
    }
    return found[:12];
}

impl cited(text: str, titles: list[str]) -> list[str] {
    def squash(t: str) -> str {
        return " ".join(re.findall(r"[a-z0-9]+", t.lower()));
    }
    named: list[str] = [];
    for inside in re.findall(r"\[([^\]\n]{2,300})\]", text) {
        for part in re.split(r"[;,]", inside) {
            named.append(squash(part));
        }
    }
    out: list[str] = [];
    for t in titles {
        if squash(t) in named and t not in out {
            out.append(t);
        }
    }
    return out;
}

impl chat_history(course_id: str) -> list[ChatEntry] {
    c = my_course(course_id);
    found = [c --> [?:Chat]];
    return found[0].entries if len(found) > 0 else [];
}

impl clear_chat(course_id: str) -> bool {
    c = my_course(course_id);
    for ch in [c --> [?:Chat]] {
        ch.entries = [];
    }
    return True;
}

impl ask_tutor(course_id: str, message: str, retry: bool = False) -> Iterator[ChatPiece] {
    c = my_course(course_id);
    question = message.strip()[:4000];
    if question == "" {
        yield ChatPiece(kind="error", text="Type a question first.");
        return;
    }
    chat = my_chat(c);
    log = list(chat.entries);
    last_is_same = len(log) > 0 and log[-1].role == "user" and log[-1].text == question;
    if not (retry and last_is_same) {
        log.append(ChatEntry(id=new_id(), role="user", text=question, at=now_iso()));
    }
    chat.entries = log;
    log_activity(c, "chat", question[:80]);
    commit();
    earlier = [Turn(role=e.role, text=e.text[:1500]) for e in log[:-1][-6:]];
    context = " ".join([e.text for e in log[:-1][-2:] if e.role == "user"]);
    excerpts = retrieve(c, question, context);
    concepts = related_concepts(c, question + " " + context);
    if len(excerpts) == 0 and len(course_notes(c)) == 0 {
        text = "Your notes don't cover this yet: this course has no notes. Upload your lecture "
            "notes in the Notes tab and I'll answer from them.";
        chat.entries = log + [
            ChatEntry(id=new_id(), role="assistant", text=text, at=now_iso(), grounded=False),
        ];
        yield ChatPiece(kind="text", text=text);
        yield ChatPiece(kind="done", grounded=False);
        return;
    }
    answer = "";
    saved = False;
    try {
        for event in tutor_reply(question, excerpts, concepts, earlier) {
            if event.kind == ByEventKind.TEXT {
                answer += event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
        titles = [n.title for n in course_notes(c)];
        cites = cited(answer, titles);
        grounded = not answer.lower().startswith("your notes don") and len(cites) > 0;
        if not grounded {
            cites = [];
        }
        chat.entries = log + [
            ChatEntry(
                id=new_id(),
                role="assistant",
                text=answer,
                at=now_iso(),
                citations=cites,
                grounded=grounded,
            ),
        ];
        saved = True;
        yield ChatPiece(kind="done", citations=cites, grounded=grounded);
    } except ByError as failure {
        saved = True;
        yield ChatPiece(
            kind="error",
            text="The tutor could not answer just now. Your question is saved: try again.",
        );
    } finally {
        if not saved and answer != "" {
            chat.entries = log + [
                ChatEntry(
                    id=new_id(), role="assistant", text=answer + " …", at=now_iso(), grounded=False
                ),
            ];
        }
    }
}
