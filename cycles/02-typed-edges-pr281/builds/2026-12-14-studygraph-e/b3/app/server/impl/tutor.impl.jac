impl stems(text: str) -> set[str] {
    out: set[str] = set();
    word = "";
    for ch in text.lower() + " " {
        if ch.isalnum() {
            word += ch;
        } else {
            if len(word) >= 2 and word not in STOP {
                out.add(word[:6]);
            }
            word = "";
        }
    }
    return out;
}

impl passages(c: Course, size: int = 1100) -> list[Passage] {
    out: list[Passage] = [];
    for n in course_notes(c) {
        if n.text.strip() == "" {
            continue;
        }
        chunk = "";
        for para in n.text.split("\n\n") {
            p = para.strip();
            if p == "" {
                continue;
            }
            if chunk != "" and len(chunk) + len(p) > size {
                out.append(Passage(note=n, text=chunk, words=stems(chunk)));
                chunk = "";
            }
            while len(p) > size * 2 {
                out.append(Passage(note=n, text=p[:size], words=stems(p[:size])));
                p = p[size:];
            }
            chunk = (chunk + "\n\n" + p) if chunk != "" else p;
        }
        if chunk != "" {
            out.append(Passage(note=n, text=chunk, words=stems(chunk)));
        }
    }
    return out;
}

impl best_passages(pool: list[Passage], query: set[str], most: int = 7) -> list[Passage] {
    if len(query) == 0 or len(pool) == 0 {
        return [];
    }
    df: dict[str, int] = {};
    for p in pool {
        for w in query {
            if w in p.words {
                df[w] = df.get(w, 0) + 1;
            }
        }
    }
    scored: list[tuple[float, int]] = [];
    for (i, p) in enumerate(pool) {
        s = 0.0;
        for w in query {
            if w in p.words {
                s += 1.0 + len(pool) / (1.0 + df[w]);
            }
        }
        if s > 0.0 {
            scored.append((s, i));
        }
    }
    scored = sorted(scored, key=lambda (t: tuple[float, int]) -> float { -t[0] });
    if len(scored) == 0 {
        return [];
    }
    top = scored[0][0];
    return [pool[t[1]] for t in scored[:most] if t[0] >= top * 0.25];
}

impl chat_of(c: Course) -> Chat {
    found = [c ->:HasChat:->];
    if found {
        return found[0];
    }
    return c +>:HasChat:+> Chat();
}

impl past_turns(turns: list[ChatTurn], most: int = 6000) -> str {
    lines: list[str] = [];
    size = 0;
    for t in reversed(turns) {
        if t.failed or t.text.strip() == "" {
            continue;
        }
        line = ("Student: " if t.role == "user" else "Tutor: ") + t.text.strip();
        if size + len(line) > most and len(lines) > 0 {
            break;
        }
        lines.append(line[:most]);
        size += len(line);
    }
    return "\n\n".join(reversed(lines)) if len(lines) > 0 else "(This is the first question.)";
}

impl cite_text(text: str, labels: list[str]) -> str {
    out = "";
    pos = 0;
    while True {
        start = text.find("[", pos);
        if start < 0 {
            break;
        }
        end = text.find("]", start);
        if end < 0 {
            break;
        }
        inner = text[start + 1:end];
        tokens = inner.replace(",", " ").replace(";", " ").split();
        names: list[str] = [];
        ok = len(tokens) > 0;
        for tok in tokens {
            if tok.lower() == "and" {
                continue;
            }
            if len(tok) >= 2 and tok[0] in "Ss" and tok[1:].isdigit() {
                k = int(tok[1:]) - 1;
                if 0 <= k and k < len(labels) {
                    if labels[k] not in names {
                        names.append(labels[k]);
                    }
                    continue;
                }
            }
            ok = False;
        }
        if ok and len(names) > 0 {
            out += text[pos:start] + "[" + "; ".join(names) + "]";
        } else {
            out += text[pos:end + 1];
        }
        pos = end + 1;
    }
    return out + text[pos:];
}

impl cited_notes(text: str, chosen: list[Passage]) -> list[NoteRef] {
    refs: list[NoteRef] = [];
    seen: set[str] = set();
    for (i, p) in enumerate(chosen) {
        tag = "S" + str(i + 1);
        if (tag + "]") in text
            or (tag + ",") in text
            or (tag + ";") in text
            or (tag + " ") in text
        {
            nid = jid(p.note);
            if nid not in seen {
                seen.add(nid);
                refs.append(NoteRef(id=nid, title=p.note.title));
            }
        }
    }
    return refs;
}

impl chat_history(course_id: str) -> list[ChatTurn] {
    c = my_course(course_id);
    found = [c ->:HasChat:->];
    return found[0].turns if found else [];
}

impl clear_chat(course_id: str) -> bool {
    c = my_course(course_id);
    for ch in [c ->:HasChat:->] {
        ch.turns = [];
        ch.history = [];
    }
    return True;
}

impl ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece] {
    c = my_course(course_id);
    asked = question.strip();
    if asked == "" {
        raise RemoteRejected(detail="Type a question first.");
    }
    if len(asked) > 2000 {
        raise RemoteRejected(detail="That question is too long. Keep it under 2,000 characters.");
    }
    ch = chat_of(c);
    turns = list(ch.turns);
    if len(turns) >= 2
        and turns[-1].failed
        and turns[-2].role == "user"
        and turns[-2].text == asked
    {
        turns = turns[:-2];
    }
    earlier = past_turns(turns);
    turns.append(ChatTurn(role="user", text=asked, sources=[], made=now_stamp(), failed=False));
    ch.turns = turns;
    commit();
    finished = False;
    try {
        pool = passages(c);
        if len(pool) == 0 {
            reply = "You haven't added any notes to this course yet, so I have nothing to answer "
                "from. Upload your lecture notes in the Notes tab and ask me again.";
            yield ChatPiece(kind="text", text=reply, sources=[]);
            ch.turns = turns + [
                ChatTurn(role="assistant", text=reply, sources=[], made=now_stamp(), failed=False),
            ];
            finished = True;
            yield ChatPiece(kind="done", text=reply, sources=[]);
            return;
        }
        query = stems(asked);
        recent = [t.text for t in turns[:-1] if t.role == "user" and not t.failed];
        if len(recent) > 0 {
            query = query | stems(recent[-1]);
        }
        chosen = best_passages(pool, query);
        labels = [p.note.title for p in chosen];
        yield ChatPiece(
            kind="sources",
            text="",
            sources=[NoteRef(id=jid(p.note), title=p.note.title) for p in chosen],
        );
        block = "\n\n".join([
            f"[S{i + 1}] from note \"{p.note.title}\":\n{p.text}"
            for (i, p) in enumerate(chosen)
        ]);
        if block == "" {
            block = "(No passage in the student's notes matches this question.)";
        }
        ks = [k for k in course_concepts(c) if len(stems(k.name) & query) > 0][:12];
        concepts = "\n".join([f"- {k.name}: {k.definition}" for k in ks]);
        if concepts == "" {
            concepts = "Concepts in these notes: "
                + ", ".join([k.name for k in course_concepts(c)][:80]);
        }
        answer = "";
        for ev in tutor_reply(asked, c.name, block, concepts, earlier) {
            if ev.kind == ByEventKind.TEXT and ev.text != "" {
                answer += ev.text;
                yield ChatPiece(kind="text", text=ev.text, sources=[]);
            }
        }
        if answer.strip() == "" {
            raise ByError("The tutor gave an empty answer.");
        }
        refs = cited_notes(answer, chosen);
        final = cite_text(answer.strip(), labels);
        ch.turns = turns + [
            ChatTurn(role="assistant", text=final, sources=refs, made=now_stamp(), failed=False),
        ];
        touch_activity();
        finished = True;
        yield ChatPiece(kind="done", text=final, sources=refs);
    } except ByError as e {
        msg = friendly_error(e);
        ch.turns = turns + [
            ChatTurn(role="assistant", text=msg, sources=[], made=now_stamp(), failed=True),
        ];
        finished = True;
        yield ChatPiece(kind="error", text=msg, sources=[]);
    } finally {
        if not finished {
            ch.turns = turns + [
                ChatTurn(
                    role="assistant",
                    text="The answer was interrupted before it finished.",
                    sources=[],
                    made=now_stamp(),
                    failed=True,
                ),
            ];
        }
    }
}
