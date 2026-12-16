impl words_of(text: str) -> list[str] {
    out: list[str] = [];
    for w in re.findall(r"[a-z0-9+]+", text.lower()) {
        if len(w) > 2 and w not in STOP {
            out.append(w[:-1] if len(w) > 4 and w.endswith("s") and not w.endswith("ss") else w);
        }
    }
    return out;
}

impl pieces_of(text: str) -> list[str] {
    paragraphs = [p.strip() for p in re.split(r"\n\s*\n", text) if p.strip() != ""];
    out: list[str] = [];
    current = "";
    for p in paragraphs {
        if len(current) + len(p) + 2 > PIECE_CHARS and current != "" {
            out.append(current);
            current = "";
        }
        if len(p) > PIECE_CHARS {
            for i in range(0, len(p), PIECE_CHARS) {
                out.append(p[i:i + PIECE_CHARS]);
            }
        } else {
            current = (current + "\n\n" + p) if current != "" else p;
        }
    }
    if current != "" {
        out.append(current);
    }
    return out;
}

impl find_sources(course: Course, question: str, previous: str) -> list[Source] {
    asked = words_of(question);
    if len(asked) < 2 and previous != "" {
        asked = asked + words_of(previous);
    }
    if len(asked) == 0 {
        return [];
    }
    lowered = question.lower() + " " + previous.lower();
    boosted: list[Note] = [];
    for k in [course ->:HasConcept:->] {
        if len(k.name) > 2 and k.name.lower() in lowered {
            boosted = boosted + [n for n in [k ->:FromNote:->] if n not in boosted];
        }
    }
    scored: list[tuple[float, str, str]] = [];
    for n in [course ->:HasNote:->] {
        if n.status != "ready" or n.text == "" {
            continue;
        }
        for piece in pieces_of(n.text) {
            have = words_of(piece);
            if len(have) == 0 {
                continue;
            }
            score = 0.0;
            for w in set(asked) {
                hits = have.count(w);
                if hits > 0 {
                    score += 1.0 + min(hits, 5) * 0.2;
                }
            }
            if score > 0.0 and n in boosted {
                score += 1.0;
            }
            if score > 0.0 {
                scored.append((score, n.title, piece));
            }
        }
    }
    best = sorted(scored, key=lambda (s: tuple[float, str, str]) -> float { -s[0] })[:6];
    return [Source(note=s[1], excerpt=s[2]) for s in best];
}

impl course_chat(course: Course) -> Chat {
    found = [course ->:HasChat:->];
    if found {
        return found[0];
    }
    return course +>:HasChat:+> Chat();
}

impl citations_in(text: str, titles: list[str]) -> list[str] {
    out: list[str] = [];
    for m in re.findall(r"\[\[([^\]]+)\]\]", text) {
        name = m.strip();
        for t in titles {
            if t.lower() == name.lower() and t not in out {
                out.append(t);
            }
        }
    }
    return out;
}

impl tutor_home(course_id: str) -> TutorHome {
    c = my_course(course_id);
    found = [c ->:HasChat:->];
    turns: list[ChatTurnView] = [];
    if found {
        turns = [
            ChatTurnView(role=t.role, text=t.text, citations=t.citations, created=t.created)
            for t in found[0].turns
        ];
    }
    ranked = sorted(
        [c ->:HasConcept:->],
        key=lambda (k: Concept) -> int { -(len([k ->:Relates:->]) + len([k <-:Relates:<-])) },
    );
    starters: list[str] = [];
    if len(ranked) > 0 {
        starters.append(f"Explain {ranked[0].name} in simple terms.");
    }
    if len(ranked) > 1 {
        starters.append(f"How is {ranked[1].name} related to {ranked[0].name}?");
    }
    weakest = sorted(
        [c ->:HasConcept:->],
        key=lambda (k: Concept) -> float { k.mastery + (0.0 if k.reviews > 0 else 0.5) },
    );
    if weakest and weakest[0] not in ranked[:2] {
        starters.append(f"Help me understand {weakest[0].name}.");
    }
    if len(ranked) > 0 {
        starters.append("Summarize the key points of my notes.");
    }
    return TutorHome(
        turns=turns,
        starters=starters,
        notes=len([n for n in [c ->:HasNote:->] if n.status == "ready"]),
    );
}

impl clear_chat(course_id: str) -> bool {
    c = my_course(course_id);
    for chat in [c ->:HasChat:->] {
        chat.turns = [];
    }
    return True;
}

impl ask_tutor(course_id: str, message: str) -> Iterator[ChatPiece] {
    c = my_course(course_id);
    question = message.strip()[:2000];
    if question == "" {
        yield ChatPiece(kind="error", text="Type a question first.");
        return;
    }
    chat = course_chat(c);
    previous = "";
    for t in reversed(chat.turns) {
        if t.role == "user" {
            previous = t.text;
            break;
        }
    }
    sources = find_sources(c, question, previous);
    titles = [n.title for n in [c ->:HasNote:->]];
    yield ChatPiece(kind="sources", citations=sorted(set([s.note for s in sources])));
    concepts = [k.name for k in [c ->:HasConcept:->]][:200];
    recent = [PastTurn(role=t.role, text=t.text[:1500]) for t in chat.turns[-6:]];
    answer = "";
    finished = False;
    try {
        for event in tutor(question, sources, concepts, recent) {
            if event.kind == ByEventKind.TEXT {
                answer = answer + event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
        finished = True;
    } except ByError as err {
        yield ChatPiece(
            kind="error", text="The tutor could not answer right now. Please try again."
        );
    } finally {
        if answer.strip() != "" {
            t0 = now();
            cites = citations_in(answer, titles);
            chat.turns = chat.turns + [
                ChatTurn(role="user", text=question, created=t0),
                ChatTurn(
                    role="assistant",
                    text=answer if finished else answer + " …",
                    citations=cites,
                    created=t0,
                ),
            ];
            mark_studied();
        }
    }
    if finished {
        yield ChatPiece(kind="done", citations=citations_in(answer, titles));
    }
}
