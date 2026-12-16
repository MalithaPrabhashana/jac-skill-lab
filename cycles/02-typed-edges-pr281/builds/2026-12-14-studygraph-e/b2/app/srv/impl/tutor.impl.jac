impl msg_view(m: ChatMsg, titles: dict[str, str]) -> ChatView {
    return ChatView(
        id=jid(m),
        role=m.role,
        text=m.text,
        cites=[NoteRef(id=i, title=titles.get(i, "a deleted note")) for i in m.cites],
        failed=m.failed,
        at=m.at,
    );
}

impl note_titles(c: Course) -> dict[str, str] {
    out: dict[str, str] = {};
    for n in [c ->:HasNote:->] {
        out[jid(n)] = n.title;
    }
    return out;
}

impl messages_of(c: Course) -> list[ChatMsg] {
    return sorted([c ->:HasMsg:->], key=lambda (m: ChatMsg) -> float { m.at });
}

impl terms_of(text: str) -> set[str] {
    out: set[str] = set();
    for w in re.split(r"[^a-z0-9+\-]+", text.lower()) {
        word: str = w;
        if len(word) > 2 and word not in STOP {
            out.add(word);
        }
    }
    return out;
}

impl relevant_chunks(c: Course, query: str, budget: int = 12000) -> list[NoteChunk] {
    notes = [n for n in [c ->:HasNote:->] if n.status == "ready" and n.text != ""];
    total = sum([len(n.text) for n in notes]);
    if total <= budget {
        return [NoteChunk(note=n.title, text=n.text) for n in notes];
    }
    wanted = terms_of(query);
    scored: list[tuple[float, int, NoteChunk]] = [];
    order = 0;
    for n in notes {
        paras = n.text.split("\n\n");
        current = "";
        pieces: list[str] = [];
        for p in paras {
            if len(current) + len(p) > 1200 and current != "" {
                pieces.append(current);
                current = "";
            }
            current = current + ("\n\n" if current != "" else "") + p[:2400];
        }
        if current != "" {
            pieces.append(current);
        }
        for piece in pieces {
            have = terms_of(piece);
            hits = len(wanted & have);
            title_hits = len(wanted & terms_of(n.title));
            score = float(hits) + 0.5 * float(title_hits);
            order += 1;
            scored.append((score, order, NoteChunk(note=n.title, text=piece)));
        }
    }
    ranked = sorted(
        scored,
        key=lambda (s: tuple[float, int, NoteChunk]) -> float {
            -s[0] * 1000.0 + float(s[1]) / 100000.0
        },
    );
    out: list[NoteChunk] = [];
    used = 0;
    for s in ranked {
        if used + len(s[2].text) > budget {
            continue;
        }
        out.append(s[2]);
        used += len(s[2].text);
    }
    return out;
}

impl cited_ids(c: Course, answer: str) -> list[str] {
    brackets = [b.strip().lower() for b in re.findall(r"\[([^\[\]]{1,160})\]", answer)];
    out: list[str] = [];
    for n in [c ->:HasNote:->] {
        t = n.title.strip().lower();
        for b in brackets {
            if t != "" and (t == b or t in b or (len(b) > 3 and b in t)) {
                if jid(n) not in out {
                    out.append(jid(n));
                }
            }
        }
    }
    return out;
}

impl history_of(msgs: list[ChatMsg]) -> list[Message] {
    out: list[Message] = [];
    for m in msgs[-8:] {
        if m.failed or m.text.strip() == "" {
            continue;
        }
        out.append(Message(role=m.role, parts=[Part(kind=PartKind.TEXT, text=m.text[:3000])]));
    }
    return out;
}

impl chat_history(course_id: str) -> list[ChatView] {
    c = my_course(course_id);
    titles = note_titles(c);
    return [msg_view(m, titles) for m in messages_of(c)];
}

impl clear_chat(course_id: str) -> bool {
    c = my_course(course_id);
    for m in [c ->:HasMsg:->] {
        remove(m);
    }
    return True;
}

impl ask_tutor(course_id: str, message: str, retry: bool = False) -> Iterator[ChatPiece] {
    c = my_course(course_id);
    msgs = messages_of(c);
    question = message.strip();
    if retry {
        while len(msgs) > 0 and msgs[-1].role == "assistant" and msgs[-1].failed {
            remove(msgs[-1]);
            msgs = msgs[:-1];
        }
        if len(msgs) == 0 or msgs[-1].role != "user" {
            raise RemoteRejected(detail="There is no question to retry.");
        }
        question = msgs[-1].text;
        msgs = msgs[:-1];
    } else {
        if question == "" {
            raise RemoteRejected(detail="Type a question first.");
        }
        question = question[:4000];
        c +>:HasMsg:+> ChatMsg(role="user", text=question, at=now());
        commit();
    }
    titles = note_titles(c);
    recent_user = " ".join([m.text for m in msgs[-4:] if m.role == "user"]);
    chunks = relevant_chunks(c, question + " " + recent_user);
    concepts = [
        ConceptBrief(name=k.name, definition=k.definition[:200])
        for k in [c ->:HasConcept:->]
    ][:120];
    answer = "";
    try {
        if len(chunks) == 0 {
            answer = "This course has no readable notes yet, so I can't answer from your notes. "
                "Upload your lecture notes in the Notes tab and ask me again.";
            yield ChatPiece(kind="text", text=answer);
        } else {
            for event in tutor_answer(question, chunks, concepts, history_of(msgs)) {
                if event.kind == ByEventKind.TEXT {
                    answer = answer + event.text;
                    yield ChatPiece(kind="text", text=event.text);
                }
            }
        }
        reply = ChatMsg(role="assistant", text=answer, cites=cited_ids(c, answer), at=now());
        c +>:HasMsg:+> reply;
        yield ChatPiece(kind="done", message=msg_view(reply, titles));
    } except ByError as e {
        failed = ChatMsg(
            role="assistant",
            text="The tutor could not answer (" + ai_reason(e) + ").",
            failed=True,
            at=now(),
        );
        c +>:HasMsg:+> failed;
        yield ChatPiece(
            kind="error",
            text="The tutor could not answer right now. Check your connection and press Retry.",
            message=msg_view(failed, titles),
        );
    }
}
