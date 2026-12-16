impl my_chat(c: Course) -> Chat {
    found = [c --> [?:Chat]];
    if len(found) > 0 {
        return found[0];
    }
    made = Chat();
    c ++> made;
    return made;
}

impl chat_history(course_id: str) -> list[ChatTurn] {
    c = my_course(course_id);
    found = [c --> [?:Chat]];
    if len(found) == 0 {
        return [];
    }
    return found[0].turns;
}

impl clear_chat(course_id: str) -> bool {
    c = my_course(course_id);
    chat = my_chat(c);
    chat.history = [];
    chat.turns = [];
    return True;
}

impl words_of(text: str) -> list[str] {
    stop = [
        "the",
        "and",
        "for",
        "are",
        "but",
        "not",
        "you",
        "all",
        "any",
        "can",
        "had",
        "her",
        "was",
        "one",
        "our",
        "out",
        "has",
        "have",
        "how",
        "its",
        "what",
        "when",
        "where",
        "which",
        "who",
        "why",
        "with",
        "that",
        "this",
        "these",
        "those",
        "from",
        "into",
        "does",
        "did",
        "about",
        "than",
        "then",
        "them",
        "they",
        "their",
        "there",
        "been",
        "will",
        "would",
        "could",
        "should",
        "explain",
        "tell",
        "describe",
        "mean",
        "means",
        "between",
        "difference",
        "notes",
        "please",
        "some",
        "more",
        "also",
        "just",
        "like",
    ];
    cleaned = "";
    for ch in text.lower() {
        cleaned += ch if ch.isalnum() else " ";
    }
    out: list[str] = [];
    for w in cleaned.split() {
        if len(w) > 2 and w not in stop {
            out.append(w[:-1] if len(w) > 4 and w.endswith("s") and not w.endswith("ss") else w);
        }
    }
    return out;
}

impl passages_of(c: Course) -> list[Passage] {
    out: list[Passage] = [];
    for n in course_notes(c) {
        if n.text.strip() != "" {
            current = "";
            for para in n.text.split("\n") {
                piece = para.strip();
                if piece != "" {
                    if len(current) + len(piece) > 700 and current != "" {
                        out.append(Passage(note_id=jid(n), note_title=n.title, text=current));
                        current = "";
                    }
                    current = (current + "\n" + piece) if current != "" else piece;
                }
            }
            if current != "" {
                out.append(Passage(note_id=jid(n), note_title=n.title, text=current));
            }
        }
    }
    return out;
}

impl best_passages(c: Course, question: str, most: int) -> list[Passage] {
    passages = passages_of(c);
    if len(passages) == 0 {
        return [];
    }
    asked = words_of(question);
    seen: dict[str, int] = {};
    bags: list[list[str]] = [];
    for p in passages {
        bag = words_of(p.text);
        bags.append(bag);
        for w in set(bag) {
            seen[w] = seen.get(w, 0) + 1;
        }
    }
    total = float(len(passages));
    for (i, p) in enumerate(passages) {
        bag = bags[i];
        score = 0.0;
        for w in set(asked) {
            hits = bag.count(w);
            if hits > 0 {
                weight = 1.0 + math.log(total / float(seen.get(w, 1)));
                score += weight * (1.0 + math.log(float(hits)));
            }
        }
        p.score = score;
    }
    ranked = sorted(passages, key=lambda (p: Passage) -> float { -p.score });
    picked = [p for p in ranked if p.score > 0.0][:most];
    if len(picked) < 2 {
        for p in ranked {
            if len(picked) < 3 and p not in picked {
                picked.append(p);
            }
        }
    }
    return picked;
}

impl cited(text: str, sources: list[Passage]) -> list[Citation] {
    out: list[Citation] = [];
    for (i, p) in enumerate(sources) {
        n = i + 1;
        if f"[{n}]" in text or f"[{n}," in text or f", {n}]" in text {
            out.append(Citation(n=n, note_id=p.note_id, note_title=p.note_title));
        }
    }
    return out;
}

impl ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece] {
    c = my_course(course_id);
    asked = question.strip();
    if asked == "" {
        raise RemoteRejected(detail="Type a question first.");
    }
    chat = my_chat(c);
    before = list(chat.turns);
    chat.turns = before + [ChatTurn(role="user", text=asked, at=now_iso())];
    mark_active();
    commit();
    if len([n for n in course_notes(c) if n.text.strip() != ""]) == 0 {
        reply = "There are no processed notes in this course yet, so I have nothing to answer "
            "from. Upload your notes in the Notes tab and ask me again.";
        chat.turns = chat.turns + [
            ChatTurn(role="assistant", text=reply, at=now_iso(), covered=False),
        ];
        yield ChatPiece(kind="text", text=reply, covered=False);
        yield ChatPiece(kind="done", covered=False);
        return;
    }
    sources = best_passages(
        c, asked + " " + " ".join([t.text for t in before[-2:] if t.role == "user"]), 6
    );
    numbered = [Source(n=i + 1, note=p.note_title, text=p.text) for (i, p) in enumerate(sources)];
    concepts = [
        ConceptBrief(name=k.name, definition=k.definition[:200])
        for k in course_concepts(c)
    ][:80];
    recent = latest_turns(chat.history, 12000);
    size = len(recent);
    full = "";
    shown = "";
    decided = False;
    covered = True;
    finished = False;
    try {
        for event in tutor_reply(asked, numbered, concepts, recent) {
            if event.kind == ByEventKind.TEXT {
                full += event.text;
                if not decided {
                    lead = full.lstrip();
                    if len(lead) >= len(MARKER) or not MARKER.startswith(lead) {
                        decided = True;
                        if lead.startswith(MARKER) {
                            covered = False;
                            shown = lead[len(MARKER):].lstrip();
                        } else {
                            shown = lead;
                        }
                        if shown != "" {
                            yield ChatPiece(kind="text", text=shown, covered=covered);
                        }
                    }
                } else {
                    piece = event.text.lstrip() if shown == "" else event.text;
                    if piece != "" {
                        shown += piece;
                        yield ChatPiece(kind="text", text=piece, covered=covered);
                    }
                }
            }
        }
        if not decided {
            lead = full.strip();
            covered = not lead.startswith(MARKER);
            shown = lead[len(MARKER):].strip() if not covered else lead;
            yield ChatPiece(kind="text", text=shown, covered=covered);
        }
        citations = cited(shown, sources) if covered else [];
        chat.history = chat.history + recent[size:];
        chat.turns = chat.turns + [
            ChatTurn(
                role="assistant",
                text=shown.strip(),
                at=now_iso(),
                citations=citations,
                covered=covered,
            ),
        ];
        finished = True;
        yield ChatPiece(kind="done", citations=citations, covered=covered);
    } except ByError as e {
        chat.turns = before;
        finished = True;
        yield ChatPiece(kind="error", text="The tutor could not answer right now. " + str(e));
    } finally {
        if not finished {
            if shown.strip() != "" {
                chat.turns = chat.turns + [
                    ChatTurn(
                        role="assistant",
                        text=shown.strip() + " …(stopped)",
                        at=now_iso(),
                        citations=cited(shown, sources),
                        covered=covered,
                    ),
                ];
            } else {
                chat.turns = before;
            }
        }
    }
}
