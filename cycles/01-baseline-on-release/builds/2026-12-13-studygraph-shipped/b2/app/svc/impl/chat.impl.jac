impl turn_view(t: Turn) -> TurnView {
    (state, error) = (t.state, t.error);
    if state == TurnState.WRITING and jid(t) not in writing {
        state = TurnState.FAILED;
        error = "This answer was interrupted.";
    }
    return TurnView(
        id=jid(t),
        question=t.question,
        answer=t.answer,
        cites=t.cites,
        covered=t.covered,
        state=state,
        error=error,
        created=t.created,
    );
}

impl chosen_passages(notes: list[Note], about: str) -> list[Passage] {
    all: list[Passage] = [];
    for (i, n) in enumerate(notes) {
        for p in pieces(n.text, 1200) {
            all.append(Passage(note=i + 1, title=n.title, text=p));
        }
    }
    if sum([len(p.text) for p in all]) <= MOST_TEXT {
        return all;
    }
    order = rank(about, [f"{p.title} {p.text}" for p in all]);
    picked: list[int] = [];
    room = MOST_TEXT;
    for i in order + [i for i in range(len(all)) if i not in order] {
        if len(all[i].text) > room {
            break;
        }
        room -= len(all[i].text);
        picked.append(i);
    }
    return [all[i] for i in sorted(picked)];
}

impl chosen_concepts(c: Course, notes: list[Note], about: str) -> list[KnownConcept] {
    all = concepts_of(c);
    if len(all) > 60 {
        all = [all[i] for i in rank(about, [f"{k.name} {k.definition}" for k in all])[:60]];
    }
    ids = [jid(n) for n in notes];
    return [
        KnownConcept(
            name=k.name,
            definition=k.definition,
            notes=[ids.index(jid(n)) + 1 for n in [k ->:FoundIn:->] if jid(n) in ids],
        )
        for k in all
    ];
}

impl list_turns(course: str) -> list[TurnView] {
    return [turn_view(t) for t in turns_of(course_of(course))];
}

impl ask_tutor(course: str, question: str, again: str) -> Iterator[TutorPiece] {
    c = course_of(course);
    asked = question.strip();
    if asked == "" or len(asked) > 2000 {
        raise RemoteRejected(detail="Ask a question of up to 2,000 characters.");
    }
    notes = [n for n in notes_of(c) if n.text != ""];
    if len(notes) == 0 {
        raise RemoteRejected(
            detail="Upload a note first, so the tutor has something to answer from."
        );
    }
    earlier = [
        Earlier(question=t.question, answer=t.answer)
        for t in turns_of(c)
        if t.state == TurnState.DONE and jid(t) != again
    ][-6:];
    t: Turn | None = None;
    for old in turns_of(c) {
        if jid(old) == again and jid(old) not in writing {
            t = old;
        }
    }
    if t is None {
        t = c ++> Turn(question=asked, created=time.time());
    }
    (t.answer, t.cites, t.covered, t.state, t.error) = ("", [], True, TurnState.WRITING, "");
    writing.add(jid(t));
    commit();
    try {
        yield TutorPiece(turn=turn_view(t));
        about = asked if len(earlier) == 0 else f"{asked} {asked} {earlier[-1].question}";
        head = "";
        opened = False;
        for event in tutor(
            c.name, asked, chosen_passages(notes, about), chosen_concepts(c, notes, about), earlier
        ) {
            if event.kind != ByEventKind.TEXT {
                continue;
            }
            piece = event.text;
            if not opened {
                head = head + piece;
                if "\n" not in head.lstrip() and len(head) < 24 {
                    continue;
                }
                (first, _, rest) = head.lstrip().partition("\n");
                word = first.strip().strip(".:*").upper();
                piece = rest.lstrip() if word in ["YES", "NO"] else head;
                t.covered = word != "NO";
                opened = True;
            }
            if t.answer == "" {
                piece = piece.lstrip();
            }
            t.answer = t.answer + piece;
            if piece != "" {
                yield TutorPiece(text=piece);
            }
        }
        if not opened and head.strip().upper() not in ["YES", "NO"] {
            t.answer = head.strip();
        }
        if t.answer.strip() == "" {
            (t.state, t.error) = (TurnState.FAILED, "The AI gave no answer this time.");
        } else {
            numbers = cited(t.answer) if t.covered else [];
            t.cites = [
                CiteView(number=n, id=jid(notes[n - 1]), title=notes[n - 1].title)
                for n in numbers
                if n >= 1 and n <= len(notes)
            ];
            t.state = TurnState.DONE;
        }
    } except ByError as e {
        (t.state, t.error) = (TurnState.FAILED, trouble(e));
    } finally {
        if t.state == TurnState.WRITING {
            (t.state, t.error) = (TurnState.FAILED, "This answer was interrupted.");
        }
        writing.discard(jid(t));
        commit();
    }
    yield TutorPiece(turn=turn_view(t));
}
