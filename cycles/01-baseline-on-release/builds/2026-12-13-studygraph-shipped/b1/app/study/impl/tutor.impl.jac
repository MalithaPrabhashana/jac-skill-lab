impl exchange_view(exchange: Exchange) -> ExchangeView {
    return ExchangeView(
        id=jid(exchange),
        question=exchange.question,
        answer=exchange.answer,
        asked=exchange.asked,
        citations=citations(exchange),
    );
}

impl citations(exchange: Exchange) -> list[Citation] {
    found: list[Citation] = [];
    for note in [exchange ->:Cites:->] {
        for cite in [edge exchange ->:Cites:-> note] {
            found.append(Citation(number=cite.number, note_id=jid(note), title=note.title));
        }
    }
    return sorted(found, key=lambda (c: Citation) -> int { c.number });
}

impl passages_of(notes: list[Note]) -> list[Passage] {
    return [
        Passage(note_number=n + 1, note_title=note.title, text=part)
        for (n, note) in enumerate(notes)
        for part in split_text(note.text, 1200)
    ];
}

impl talk_so_far(course: Course) -> list[Turn] {
    return [
        Turn(question=e.question, answer=re.sub(r"\[\d+\]", "", e.answer))
        for e in [course ->:Asked:->][?:Exchange, answer != ""][-6:]
    ];
}

impl tidy_citations(answer: str, most: int) -> tuple[str, list[int]] {
    def spread(m: re.Match) -> str {
        return "".join([f"[{n}]" for n in re.findall(r"\d+", m.group(0))]);
    }
    spaced = re.sub(r"\[\d+(?:\s*[,;]\s*\d+)+\]", spread, answer.strip());
    used: list[int] = [];
    for n in [int(d) for d in re.findall(r"\[(\d+)\]", spaced)] {
        if 1 <= n <= most and n not in used {
            used.append(n);
        }
    }
    def known(m: re.Match) -> str {
        return m.group(0) if int(m.group(1)) in used else "";
    }
    return (re.sub(r"\[(\d+)\]", known, spaced), used);
}

impl starters(course: Course) -> list[str] {
    concepts = sorted(concepts_of(course), key=lambda (c: Concept) -> int { -len([c <-->]) });
    asks = [f"Explain {c.name} in simple terms" for c in concepts[:2]];
    if len(concepts) > 3 {
        asks.append(f"How are {concepts[0].name} and {concepts[2].name} connected?");
    }
    return asks;
}

impl open_chat(course_id: str) -> ChatView {
    course = my_course(course_id);
    return ChatView(
        notes=len([n for n in [course ->:HasNote:->] if n.text != ""]),
        starters=starters(course),
        exchanges=[exchange_view(e) for e in [course ->:Asked:->]],
    );
}

impl clear_chat(course_id: str) {
    for exchange in [my_course(course_id) ->:Asked:->] {
        remove(exchange);
    }
}

impl ask_tutor(course_id: str, question: str, retry_id: str = "") -> Iterator[Piece] {
    course = my_course(course_id);
    notes = [n for n in [course ->:HasNote:->] if n.text != ""];
    if not notes {
        raise RemoteRejected(
            detail="Upload some notes first, so the tutor has something to answer from."
        );
    }
    waiting = [e for e in [course ->:Asked:->] if jid(e) == retry_id and e.answer == ""];
    if waiting {
        exchange = waiting[0];
    } else {
        words = question.strip()[:4000];
        if words == "" {
            raise RemoteRejected(detail="Write a question first.");
        }
        exchange = course +>:Asked:+> Exchange(question=words, asked=time.time());
        commit();
    }
    yield Piece(kind=PieceKind.START, exchange=exchange_view(exchange));
    history = talk_so_far(course);
    library = NoteSearch(passages=passages_of(notes));
    tools: list[ByTool] = [library.search_notes];
    shown = library.passages;
    if sum([len(p.text) for p in shown]) > WHOLE_NOTES {
        before = [e.question for e in [course ->:Asked:->] if e.answer != ""][-1:];
        shown = library.ranked(" ".join([exchange.question] + before), 16);
    }
    answer = "";
    try {
        for event in tutor_answer(
            exchange.question, course.name, known_concepts(course), shown, history, tools
        ) {
            if event.kind == ByEventKind.TEXT {
                answer += event.text;
                yield Piece(kind=PieceKind.TEXT, text=event.text);
            }
        }
    } except ByError as e {
        yield Piece(kind=PieceKind.PROBLEM, text=explain_ai_error(e));
        return;
    }
    (clean, used) = tidy_citations(answer, len(notes));
    if clean == "" {
        yield Piece(kind=PieceKind.PROBLEM, text="The tutor had nothing to say. Try again.");
        return;
    }
    exchange.answer = clean;
    present = [course ->:HasNote:->];
    for n in used {
        if notes[n - 1] in present {
            exchange +>:Cites(number=n):+> notes[n - 1];
        }
    }
    commit();
    yield Piece(kind=PieceKind.DONE, exchange=exchange_view(exchange));
}
