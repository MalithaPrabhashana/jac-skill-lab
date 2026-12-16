impl words_of(text: str) -> list[str] {
    return [w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP and len(w) > 1];
}

impl passages_of(course: Course) -> list[Passage] {
    out: list[Passage] = [];
    for n in notes_of(course) {
        if n.status != "ready" or n.text == "" {
            continue;
        }
        piece = "";
        for line in n.text.split("\n") {
            if len(piece) + len(line) > 900 and piece.strip() != "" {
                out.append(Passage(note=n.title, text=piece.strip()));
                piece = "";
            }
            piece = piece + line + "\n";
        }
        if piece.strip() != "" {
            out.append(Passage(note=n.title, text=piece.strip()));
        }
    }
    return out;
}

impl best_passages(all: list[Passage], query: str, most: int) -> list[Passage] {
    if sum([len(p.text) for p in all]) <= WHOLE {
        return all;
    }
    wanted = set(words_of(query));
    counts: dict[str, int] = {};
    bags: list[set[str]] = [];
    for p in all {
        bag = set(words_of(p.note + " " + p.text));
        bags.append(bag);
        for w in bag {
            counts[w] = counts.get(w, 0) + 1;
        }
    }
    scored: list[tuple[float, int]] = [];
    for (i, bag) in enumerate(bags) {
        score = 0.0;
        for w in wanted {
            if w in bag {
                score += math.log(1.0 + len(all) / counts[w]);
            }
        }
        scored.append((score, i));
    }
    ranked = sorted(scored, key=lambda (t: tuple[float, int]) -> float { -t[0] });
    return [all[t[1]] for t in ranked[:most] if t[0] > 0.0];
}

impl squash(text: str) -> str {
    return re.sub(r"[^a-z0-9]+", " ", text.lower()).strip();
}

impl cited(answer: str, titles: list[str]) -> list[str] {
    out: list[str] = [];
    for found in re.findall(r"\[([^\[\]]{1,120})\]", answer) {
        for part in found.split(";") {
            name = squash(part);
            if name == "" {
                continue;
            }
            hit = [t for t in titles if squash(t) == name];
            if len(hit) == 0 {
                hit = [
                    t
                    for t in titles
                    if len(squash(t)) > 2 and (squash(t) in name or name in squash(t))
                ];
            }
            for t in hit {
                if t not in out {
                    out.append(t);
                }
            }
        }
    }
    return out;
}

impl turns_of(course: Course) -> list[ChatTurn] {
    return sorted([course ->:Said:->], key=lambda (t: ChatTurn) -> float { t.at });
}

impl turn_view(t: ChatTurn) -> ChatTurnView {
    return ChatTurnView(id=jid(t), role=t.role, text=t.text, at=t.at, citations=t.citations);
}

impl forget_chat(course: Course) {
    for t in [course ->:Said:->] {
        remove(t);
    }
}

impl chat_history(course_id: str) -> list[ChatTurnView] {
    return [turn_view(t) for t in turns_of(my_course(course_id))];
}

impl clear_chat(course_id: str) -> bool {
    forget_chat(my_course(course_id));
    return True;
}

impl ask_tutor(course_id: str, message: str) -> Iterator[ChatPiece] {
    course = my_course(course_id);
    question = message.strip()[:4000];
    if question == "" {
        raise RemoteRejected(detail="Type a question first.");
    }
    history = turns_of(course);
    asked = course +>:Said:+> ChatTurn(role="user", text=question, at=now());
    commit();
    yield ChatPiece(kind="asked", turn=turn_view(asked));
    every = passages_of(course);
    if len(every) == 0 {
        reply = "This course has no processed notes yet, so I have nothing to answer from. Upload "
            "your lecture notes on the Notes tab and ask me again.";
        said = course +>:Said:+> ChatTurn(role="assistant", text=reply, at=now());
        yield ChatPiece(kind="text", text=reply);
        yield ChatPiece(kind="done", turn=turn_view(said));
        return;
    }
    recent: list[Turn] = [];
    for (i, t) in enumerate(history) {
        if t.role == "user" and i + 1 < len(history) and history[i + 1].role == "assistant" {
            recent.append(Turn(role="user", text=t.text[:1000]));
            recent.append(Turn(role="assistant", text=history[i + 1].text[:1500]));
        }
    }
    recent = recent[-6:];
    follow = " ".join([t.text for t in history[-2:] if t.role == "user"]);
    chosen = best_passages(every, question + " " + follow, 10);
    names = [c.name for c in concepts_of(course)][:200];
    titles = list(set([n.title for n in notes_of(course)]));
    answer = "";
    finished = False;
    try {
        for event in tutor_reply(question, chosen, titles, names, recent) {
            if event.kind == ByEventKind.TEXT {
                answer = answer + event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
        finished = True;
    } except ByError as err {
        print("ask_tutor: AI failed:", err);
        remove(asked);
        yield ChatPiece(
            kind="error",
            text="The tutor could not answer right now. Check your connection and try again.",
        );
        return;
    } finally {
        if not finished and answer.strip() != "" {
            course +>:Said:+> ChatTurn(
                role="assistant", text=answer + " …", at=now(), citations=cited(answer, titles)
            );
        }
    }
    said = course +>:Said:+> ChatTurn(
        role="assistant", text=answer.strip(), at=now(), citations=cited(answer, titles)
    );
    mark_active();
    yield ChatPiece(kind="done", citations=said.citations, turn=turn_view(said));
}
