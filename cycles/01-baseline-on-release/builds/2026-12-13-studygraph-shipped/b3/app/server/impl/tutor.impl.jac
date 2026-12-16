impl turn_card(t: Turn) -> TurnCard {
    return TurnCard(id=jid(t), question=t.question, answer=t.answer, cites=t.cites, asked=t.asked);
}

impl single_cites(answer: str) -> str {
    return re.sub(
        r"\[\d+(?:\s*[,;]\s*\d+)+\]",
        lambda (m: re.Match) -> str { "".join([f"[{n}]" for n in re.findall(r"\d+", m.group(0))]) },
        answer,
    );
}

impl cites_in(answer: str, titles: list[Cite]) -> list[Cite] {
    used = {int(n) for n in re.findall(r"\[(\d{1,4})\]", answer)};
    return [c for c in titles if c.number in used];
}

impl chat(course_id: str) -> list[TurnCard] {
    return [turn_card(t) for t in [my_course(course_id) ->:HasTurn:->]];
}

impl ask(course_id: str, question: str) -> TurnCard {
    course = my_course(course_id);
    said = question.strip();
    if not said or len(said) > 2000 {
        raise RemoteRejected(detail="Ask a question of up to 2000 characters.");
    }
    return turn_card(course +>:HasTurn:+> Turn(question=said, asked=time.time()));
}

impl answer_turn(course_id: str, turn_id: str) -> Iterator[Piece] {
    course = my_course(course_id);
    turns = [course ->:HasTurn:->];
    found = [t for t in turns if jid(t) == turn_id];
    if not found {
        raise RemoteRejected(detail="That question isn't in this chat.");
    }
    turn = found[0];
    if turn.answer {
        yield Piece(kind=PieceKind.DONE, turn=turn_card(turn));
        return;
    }
    earlier = [t for t in turns if t.answer and t.asked < turn.asked][-6:];
    notes = [n for n in [course ->:HasNote:->] if n.text];
    if not notes {
        yield Piece(
            kind=PieceKind.PROBLEM, text="There are no notes to answer from yet. Upload some first."
        );
        return;
    }
    titles = [Cite(number=i + 1, note_id=jid(n), title=n.title) for (i, n) in enumerate(notes)];
    given: list[Passage] = [];
    for (i, n) in enumerate(notes) {
        given += [Passage(note=i, text=p) for p in pieces(n.text, 1200)];
    }
    query = turn.question + " " + (earlier[-1].question if earlier else "");
    extracts = [
        Extract(number=p.note + 1, title=notes[p.note].title, text=p.text)
        for p in best(given, query, BUDGET)
    ];
    written = "";
    try {
        for event in teach(
            turn.question,
            extracts,
            [Earlier(question=t.question, answer=t.answer) for t in earlier],
        ) {
            if event.kind == ByEventKind.TEXT {
                written += event.text;
                yield Piece(kind=PieceKind.TEXT, text=event.text);
            }
        }
    } except ByError as e {
        yield Piece(kind=PieceKind.PROBLEM, text=excuse(e));
        return;
    }
    if not written.strip() {
        yield Piece(kind=PieceKind.PROBLEM, text="The tutor had no answer this time. Try again.");
        return;
    }
    turn.answer = single_cites(written.strip());
    turn.cites = cites_in(turn.answer, titles);
    yield Piece(kind=PieceKind.DONE, turn=turn_card(turn));
}
