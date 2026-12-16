glob STOPWORDS: set[str] = {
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
    "how",
    "why",
    "who",
    "when",
    "where",
    "which",
    "does",
    "did",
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
    "these",
    "those",
    "was",
    "were",
    "has",
    "have",
    "had",
    "its",
    "it's",
    "is",
    "of",
    "to",
    "in",
    "on",
    "a",
    "an",
    "do",
    "me",
    "my",
    "explain",
    "tell",
    "please",
    "give",
    "between",
    "difference",
    "mean",
    "means",
    "notes",
    "note",
    "also",
    "than",
    "then",
    "will",
    "just",
    "like",
};

impl chat_log(course: Course) -> ChatLog {
    found = [course --> [?:ChatLog]];
    if len(found) > 0 {
        return found[0];
    }
    made = ChatLog();
    course ++> made;
    return made;
}

impl words_of(text: str) -> set[str] {
    out: set[str] = set();
    word = "";
    for ch in text.lower() + " " {
        if ch.isalnum() {
            word += ch;
        } else {
            if len(word) > 2 and word not in STOPWORDS {
                stem = word;
                if len(stem) > 4 and stem.endswith("s") and not stem.endswith("ss") {
                    stem = stem[:-1];
                }
                out.add(stem);
            }
            word = "";
        }
    }
    return out;
}

impl note_chunks(course: Course) -> list[NoteChunk] {
    chunks: list[NoteChunk] = [];
    for n in [course --> [?:Note]] {
        if n.status != "ready" or n.text.strip() == "" {
            continue;
        }
        current = "";
        for para in n.text.split("\n\n") {
            piece = para.strip();
            if piece == "" {
                continue;
            }
            if len(current) + len(piece) > 1200 and current != "" {
                chunks.append(NoteChunk(ref=0, note=n.title, text=current));
                current = "";
            }
            if len(piece) > 1600 {
                start = 0;
                while start < len(piece) {
                    chunks.append(NoteChunk(ref=0, note=n.title, text=piece[start:start + 1200]));
                    start += 1200;
                }
            } else {
                current = (current + "\n\n" + piece).strip();
            }
        }
        if current != "" {
            chunks.append(NoteChunk(ref=0, note=n.title, text=current));
        }
    }
    return chunks;
}

impl relevant_chunks(course: Course, query: str, most: int) -> list[NoteChunk] {
    chunks = note_chunks(course);
    if len(chunks) <= most {
        return chunks;
    }
    wanted = words_of(query);
    scored: list[tuple[float, int]] = [];
    for (i, c) in enumerate(chunks) {
        have = words_of(c.text);
        title_words = words_of(c.note);
        score = 0.0;
        for w in wanted {
            if w in have {
                score += 1.0;
            }
            if w in title_words {
                score += 0.5;
            }
        }
        scored.append((score, i));
    }
    ranked = sorted(
        scored, key=lambda (p: tuple[float, int]) -> tuple[float, int] { (-p[0], p[1]) }
    );
    picked = sorted([p[1] for p in ranked[:most]]);
    return [chunks[i] for i in picked];
}

impl cited_notes(answer: str, titles: list[str]) -> list[str] {
    out: list[str] = [];
    for (i, t) in enumerate(titles) {
        if f"[{i + 1}]" in answer or f"[{i + 1}," in answer or f", {i + 1}]" in answer {
            out.append(f"[{i + 1}] {t}");
        }
    }
    return out;
}

impl chat_history(course_id: str) -> list[ChatMsg] {
    course = owned_course(course_id);
    found = [course --> [?:ChatLog]];
    if len(found) == 0 {
        return [];
    }
    return found[0].messages;
}

impl clear_chat(course_id: str) -> bool {
    course = owned_course(course_id);
    for log in [course --> [?:ChatLog]] {
        log.messages = [];
    }
    return True;
}

impl ask_tutor(course_id: str, message: str) -> Iterator[ChatPiece] {
    course = owned_course(course_id);
    text = message.strip()[:4000];
    if text == "" {
        yield ChatPiece(kind="error", text="Type a question first.");
        return;
    }
    log = chat_log(course);
    msgs = log.messages;
    already = len(msgs) > 0 and msgs[-1].role == "user" and msgs[-1].text == text;
    prior = msgs[:-1] if already else msgs;
    if not already {
        log.messages = (msgs + [ChatMsg(role="user", text=text, created=now_iso())])[-300:];
        commit();
    }
    recent = [Turn(role=m.role, text=m.text[:1500]) for m in prior[-6:] if not m.failed];
    titles: list[str] = [];
    for n in [course --> [?:Note]] {
        if n.status == "ready" and n.title not in titles {
            titles.append(n.title);
        }
    }
    if len(titles) == 0 {
        reply = "I can only answer from your own notes, and this course doesn't have any processed "
            "notes yet. Upload your lecture notes in the Notes tab, then ask me again.";
        log.messages = log.messages + [ChatMsg(role="assistant", text=reply, created=now_iso())];
        commit();
        yield ChatPiece(kind="text", text=reply);
        yield ChatPiece(kind="sources", sources=[]);
        yield ChatPiece(kind="done");
        return;
    }
    follow = " ".join([t.text for t in recent[-2:] if t.role == "user"]);
    chunks = relevant_chunks(course, text + " " + follow, 8);
    for ch in chunks {
        if ch.note in titles {
            ch.ref = titles.index(ch.note) + 1;
        }
    }
    wanted = words_of(text + " " + follow);
    concepts = course_concepts(course);
    matching = [c for c in concepts if len(words_of(c.name) & wanted) > 0];
    matched_ids = set([jid(c) for c in matching]);
    briefs = [
        brief_of(c)
        for c in (matching + [c for c in concepts if jid(c) not in matched_ids])[:25]
    ];
    answer = "";
    saved = False;
    try {
        for ev in tutor_reply(recent, chunks, briefs, text) {
            if ev.kind == ByEventKind.TEXT {
                answer += ev.text;
                yield ChatPiece(kind="text", text=ev.text);
            }
        }
        srcs = cited_notes(answer, titles);
        log.messages = (
            log.messages + [ChatMsg(role="assistant", text=answer, sources=srcs, created=now_iso())]
        )[-300:];
        saved = True;
        commit();
        yield ChatPiece(kind="sources", sources=srcs);
        yield ChatPiece(kind="done");
    } except ByError as e {
        saved = True;
        yield ChatPiece(kind="error", text=friendly_error(e));
    } finally {
        if not saved and answer.strip() != "" {
            log.messages = log.messages + [
                ChatMsg(
                    role="assistant",
                    text=answer + " ... (interrupted)",
                    created=now_iso(),
                    failed=True,
                ),
            ];
        }
    }
}
