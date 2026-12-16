impl chat_of(course: Course) -> Chat {
    found = [course --> [?:Chat]];
    if found {
        return found[0];
    }
    return course ++> Chat();
}

impl entries_of(course: Course) -> list[ChatEntry] {
    return sorted([course --> [?:ChatEntry]], key=lambda (e: ChatEntry) -> float { e.created });
}

impl entry_view(e: ChatEntry) -> ChatEntryView {
    return ChatEntryView(
        id=jid(e),
        role=e.role,
        text=e.text,
        citations=e.citations,
        created=e.created,
        failed=e.failed,
    );
}

impl chat_history(course_id: str) -> list[ChatEntryView] {
    course = my_course(course_id);
    return [entry_view(e) for e in entries_of(course)];
}

impl clear_chat(course_id: str) -> bool {
    course = my_course(course_id);
    for e in entries_of(course) {
        remove(e);
    }
    for c in [course --> [?:Chat]] {
        remove(c);
    }
    return True;
}

impl terms_of(text: str) -> list[str] {
    words = re.findall(r"[a-z0-9]+", text.lower());
    out: list[str] = [];
    for w in words {
        if len(w) < 3 or w in STOP {
            continue;
        }
        stem = w[:-1] if len(w) > 4 and w.endswith("s") and not w.endswith("ss") else w;
        if stem not in out {
            out.append(stem);
        }
    }
    return out;
}

impl passages(course: Course) -> list[Excerpt] {
    out: list[Excerpt] = [];
    for n in notes_of(course) {
        if n.status != "ready" or n.text.strip() == "" {
            continue;
        }
        current = "";
        for para in re.split(r"\n\s*\n", n.text) {
            block = para.strip();
            if block == "" {
                continue;
            }
            if len(current) + len(block) > 900 and current != "" {
                out.append(Excerpt(note=n.title, text=current.strip()));
                current = "";
            }
            current = current + block[:1800] + "\n";
        }
        if current.strip() != "" {
            out.append(Excerpt(note=n.title, text=current.strip()));
        }
    }
    return out;
}

impl retrieve(course: Course, query: str) -> list[Excerpt] {
    every = passages(course);
    if sum([len(p.text) for p in every]) <= 9000 {
        return every;
    }
    terms = terms_of(query);
    scored: list[tuple[float, int]] = [];
    for (i, p) in enumerate(every) {
        low = p.text.lower() + " " + p.note.lower();
        hits = 0.0;
        for t in terms {
            if t in low {
                hits += 1.0 + min(low.count(t), 4) * 0.25;
            }
        }
        if hits > 0 {
            scored.append((hits, i));
        }
    }
    best = sorted(scored, key=lambda (s: tuple[float, int]) -> float { -s[0] })[:7];
    return [every[s[1]] for s in sorted(best, key=lambda (s: tuple[float, int]) -> int { s[1] })];
}

impl relevant_concepts(course: Course, query: str) -> list[ConceptBrief] {
    concepts = concepts_of(course);
    if len(concepts) <= 40 {
        return [ConceptBrief(name=c.name, definition=c.definition[:240]) for c in concepts];
    }
    terms = terms_of(query);
    ranked = sorted(
        concepts,
        key=lambda (c: Concept) -> int {
            -len([t for t in terms if t in (c.name + " " + c.definition).lower()])
        },
    );
    return [ConceptBrief(name=c.name, definition=c.definition[:240]) for c in ranked[:40]];
}

impl cited_titles(answer: str, titles: list[str]) -> list[str] {
    by_lower: dict[str, str] = {};
    for t in titles {
        by_lower[t.lower().strip()] = t;
    }
    out: list[str] = [];
    for m in re.findall(r"\[Note:\s*([^\]]+)\]", answer) {
        for part in str(m).split(";") {
            real = by_lower.get(part.strip().strip("\"'").lower());
            if real is not None and real not in out {
                out.append(real);
            }
        }
    }
    return out;
}

impl ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece] {
    course = my_course(course_id);
    asked = question.strip()[:4000];
    if asked == "" {
        raise RemoteRejected(detail="Type a question first.");
    }
    earlier = [e for e in entries_of(course) if e.role == "user"];
    asker = course ++> ChatEntry(role="user", text=asked, created=now());
    today_activity().chats += 1;
    commit();
    ready = [n for n in notes_of(course) if n.status == "ready"];
    if not ready {
        reply = "You haven't uploaded any notes for this course yet, so I have nothing to answer "
            "from. Add your lecture notes in the Notes tab and ask me again.";
        course ++> ChatEntry(role="assistant", text=reply, created=now());
        yield ChatPiece(kind="text", text=reply);
        yield ChatPiece(kind="done");
        return;
    }
    query = asked + " " + (earlier[-1].text if earlier else "");
    found = retrieve(course, query);
    titles = [n.title for n in notes_of(course)];
    yield ChatPiece(kind="sources", citations=sorted(set([p.note for p in found])));
    chat = chat_of(course);
    turns: list[Message] = latest_turns(chat.history, 16000);
    before = len(turns);
    answer = "";
    finished = False;
    try {
        for event in tutor(asked, course.name, found, relevant_concepts(course, query), turns) {
            if event.kind == ByEventKind.TEXT {
                answer += event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
        finished = True;
        cites = cited_titles(answer, titles);
        chat.history = chat.history + turns[before:];
        course ++> ChatEntry(role="assistant", text=answer, citations=cites, created=now());
        yield ChatPiece(kind="done", citations=cites);
    } except ByError as e {
        finished = True;
        remove(asker);
        yield ChatPiece(
            kind="error",
            text="The tutor couldn't answer right now (" + ai_reason(e) + "). Please retry.",
        );
    } finally {
        if not finished and answer.strip() != "" {
            course ++> ChatEntry(
                role="assistant",
                text=answer + " …",
                citations=cited_titles(answer, titles),
                created=now(),
                failed=True,
            );
        }
    }
}
