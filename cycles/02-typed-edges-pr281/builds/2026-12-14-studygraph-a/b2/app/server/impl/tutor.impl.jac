impl terms_of(text: str) -> list[str] {
    out: list[str] = [];
    for w in re.findall(r"[a-z0-9]+", text.lower()) {
        if len(w) > 2 and w not in STOP {
            out.append(w[0:len(w) - 1] if len(w) > 4 and w.endswith("s") else w);
        }
    }
    return out;
}

impl chunks_of(n: Note) -> list[Chunk] {
    out: list[Chunk] = [];
    buf = "";
    paras: list[str] = re.split(r"\n\s*\n|\n", n.text);
    for p in paras {
        line = p.strip();
        if line == "" {
            continue;
        }
        if len(buf) + len(line) > PASSAGE_CHARS and buf != "" {
            out.append(Chunk(note_id=jid(n), title=n.title, text=buf.strip()));
            buf = "";
        }
        buf += line + "\n";
    }
    if buf.strip() != "" {
        out.append(Chunk(note_id=jid(n), title=n.title, text=buf.strip()));
    }
    return out;
}

impl find_passages(course: Course, question: str, extra: str) -> list[Chunk] {
    wanted = terms_of(question);
    later = terms_of(extra);
    found: list[Chunk] = [];
    for n in course_notes(course) {
        if n.status != "ready" or n.text == "" {
            continue;
        }
        for ch in chunks_of(n) {
            have = terms_of(ch.text);
            score = 0.0;
            for t in set(wanted) {
                if t in have {
                    score += 1.0 + min(have.count(t), 4) * 0.25;
                }
            }
            for t in set(later) {
                if t in have {
                    score += 0.3;
                }
            }
            if question.strip().lower() in ch.text.lower() {
                score += 2.0;
            }
            if score > 0.0 {
                ch.score = score;
                found.append(ch);
            }
        }
    }
    found.sort(key=lambda (c: Chunk) -> float { -c.score });
    return found[0:MOST_PASSAGES];
}

impl find_concepts(course: Course, question: str) -> list[ConceptBrief] {
    wanted = set(terms_of(question));
    out: list[ConceptBrief] = [];
    for c in course_concepts(course) {
        names = set(terms_of(c.name));
        if len(names) > 0 and len(names & wanted) > 0 {
            out.append(ConceptBrief(name=c.name, definition=c.definition));
        }
    }
    return out[0:8];
}

impl chat_log(course: Course) -> ChatLog {
    found = [course --> [?:ChatLog]];
    if len(found) > 0 {
        return found[0];
    }
    made = ChatLog();
    course ++> made;
    return made;
}

impl refs_for(course: Course, ids: list[str]) -> list[NoteRef] {
    out: list[NoteRef] = [];
    for n in course_notes(course) {
        if jid(n) in ids {
            out.append(NoteRef(id=jid(n), title=n.title));
        }
    }
    return out;
}

impl message_of(course: Course, t: ChatTurn) -> ChatMessage {
    return ChatMessage(
        role=t.role,
        text=t.text,
        created=t.created,
        citations=refs_for(course, t.cited),
        failed=t.failed,
    );
}

impl chat_history(course_id: str) -> list[ChatMessage] {
    c = owned_course(course_id);
    return [message_of(c, t) for t in chat_log(c).turns];
}

impl clear_chat(course_id: str) -> bool {
    c = owned_course(course_id);
    chat_log(c).turns = [];
    return True;
}

impl ask_tutor(course_id: str, question: str, retry: bool = False) -> Iterator[ChatPiece] {
    c = owned_course(course_id);
    asked = question.strip()[0:2000];
    if asked == "" {
        raise RemoteRejected(detail="Type a question first.");
    }
    log = chat_log(c);
    turns = list(log.turns);
    if retry and len(turns) > 0 and turns[-1].role == "assistant" and turns[-1].failed {
        turns = turns[0:len(turns) - 1];
    }
    if not (retry and len(turns) > 0 and turns[-1].role == "user" and turns[-1].text == asked) {
        turns.append(ChatTurn(role="user", text=asked, created=time.time()));
    }
    log.turns = turns;
    commit();
    history = turns[0:len(turns) - 1];
    recent = [PastTurn(role=t.role, text=t.text[0:600]) for t in history if not t.failed][-6:];
    prior = " ".join([t.text for t in history if t.role == "user"][-2:]);
    ready = [n for n in course_notes(c) if n.status == "ready" and n.text != ""];
    if len(ready) == 0 {
        reply = "I can only answer from your notes, and this course has no processed notes yet. "
            "Upload your lecture notes in the Notes tab first, then ask me again.";
        log.turns = turns + [ChatTurn(role="assistant", text=reply, created=time.time())];
        yield ChatPiece(kind="text", text=reply);
        yield ChatPiece(kind="done");
        return;
    }
    chunks = find_passages(c, asked, prior);
    order: list[str] = [];
    for ch in chunks {
        if ch.note_id not in order {
            order.append(ch.note_id);
        }
    }
    passages = [
        Passage(ref=order.index(ch.note_id) + 1, note=ch.title, text=ch.text)
        for ch in chunks
    ];
    written = "";
    saved = False;
    try {
        for event in tutor_reply(asked, passages, find_concepts(c, asked), recent) {
            if event.kind == ByEventKind.TEXT {
                written += event.text;
                yield ChatPiece(kind="text", text=event.text);
            }
        }
        nums: list[int] = [];
        for m in re.findall(r"\[(\d+)\]", written) {
            k = int(m);
            if k not in nums {
                nums.append(k);
            }
        }
        cited: list[str] = [];
        final = written.strip();
        for k in nums {
            if 1 <= k and k <= len(order) {
                if order[k - 1] not in cited {
                    cited.append(order[k - 1]);
                }
                final = final.replace(f"[{k}]", f"[#{cited.index(order[k - 1]) + 1}]");
            } else {
                final = final.replace(f"[{k}]", "");
            }
        }
        final = final.replace("[#", "[");
        log.turns = turns + [
            ChatTurn(role="assistant", text=final, created=time.time(), cited=cited),
        ];
        saved = True;
        yield ChatPiece(kind="done", citations=refs_for(c, cited));
    } except Exception as e {
        reason = f"The tutor could not answer: {ai_problem(e)}. Use Retry to ask again.";
        log.turns = turns + [
            ChatTurn(role="assistant", text=reason, created=time.time(), failed=True),
        ];
        saved = True;
        yield ChatPiece(kind="error", text=reason);
    } finally {
        if not saved and written.strip() != "" {
            log.turns = turns + [
                ChatTurn(
                    role="assistant", text=written.strip() + " …", created=time.time(), failed=True
                ),
            ];
        }
    }
}
