impl Foundations.climb with Concept entry {
    if jid(here) in self.seen {
        return;
    }
    if self.seen {
        self.found.append(here);
    }
    self.seen.add(jid(here));
    visit [<-:Linked:kind == LinkKind.PREREQUISITE:<-];
}

impl my_course(id: str) -> Course {
    for c in [root ->:Takes:->] {
        if jid(c) == id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course isn't here.");
}

impl note_in(course: Course, id: str) -> Note {
    for n in [course ->:HasNote:->] {
        if jid(n) == id {
            return n;
        }
    }
    raise RemoteRejected(detail="That note isn't here.");
}

impl concept_in(course: Course, id: str) -> Concept {
    for c in [course ->:HasConcept:->] {
        if jid(c) == id {
            return c;
        }
    }
    raise RemoteRejected(detail="That concept isn't here.");
}

impl concept_card(c: Concept) -> ConceptCard {
    sources: list[SourceCard] = [];
    for n in [c <-:Mentions:<-] {
        for m in [edge n ->:Mentions:-> c] {
            sources.append(SourceCard(note_id=jid(n), title=n.title, passage=m.passage));
        }
    }
    return ConceptCard(
        id=jid(c),
        name=c.name,
        definition=c.definition,
        difficulty=c.difficulty,
        mastery=c.schedule.mastery,
        attempts=c.attempts,
        due=c.schedule.due,
        sources=sources,
    );
}

impl mastery_of(course: Course) -> float {
    all = [c.schedule.mastery for c in [course ->:HasConcept:->]];
    return sum(all) / len(all) if all else 0.0;
}

impl due_in(course: Course, now: float) -> list[Concept] {
    due = [c for c in [course ->:HasConcept:->] if c.schedule.due <= now];
    return weakest_first(due);
}

impl weakest_first(concepts: list[Concept]) -> list[Concept] {
    return sorted(
        concepts,
        key=lambda (c: Concept) -> tuple[float, float] { (c.schedule.mastery, c.schedule.due) },
    );
}

impl answers_in(course: Course) -> list[Question] {
    return [q for q in [course ->:HasQuiz:-> ->:Asks:->] if q.answered > 0.0];
}

impl my_streak(offset: int) -> int {
    days: set[int] = set();
    for c in [root ->:Takes:->] {
        for q in answers_in(c) {
            days.add(day_of(q.answered, offset));
        }
    }
    return streak(days, day_of(time.time(), offset));
}

impl merge(
    course: Course,
    note: Note,
    name: str,
    definition: str,
    difficulty: Difficulty,
    passage: str,
    same_as: str,
) -> Concept {
    wanted = keys(name) | (keys(same_as) if same_as else set());
    into: Concept | None = None;
    for c in [course ->:HasConcept:->] {
        if keys(c.name) & wanted {
            into = c;
            break;
        }
    }
    if into is None {
        into = Concept(
            name=name.strip(),
            definition=definition.strip(),
            difficulty=difficulty,
            schedule=Schedule(),
        );
        course +>:HasConcept:+> into;
    }
    if not [edge note ->:Mentions:-> into] {
        note +>:Mentions(passage=passage.strip()):+> into;
    }
    return into;
}

impl link(source: Concept, target: Concept, kind: LinkKind) -> bool {
    if source is target or [edge source ->:Linked:-> target] or [edge target ->:Linked:-> source] {
        return False;
    }
    if kind == LinkKind.PREREQUISITE and target in (source spawn Foundations()).found {
        return False;
    }
    source +>:Linked(kind=kind):+> target;
    return True;
}

impl links_of(course: Course) -> list[LinkCard] {
    made: list[LinkCard] = [];
    for c in [course ->:HasConcept:->] {
        for t in [c ->:Linked:->] {
            for e in [edge c ->:Linked:-> t] {
                made.append(LinkCard(source=jid(c), target=jid(t), kind=e.kind));
            }
        }
    }
    return made;
}

impl forget_note(note: Note) {
    for c in [note ->:Mentions:->] {
        if len([c <-:Mentions:<-]) == 1 {
            remove(c);
        }
    }
    remove(note);
}

impl forget_course(course: Course) {
    for c in [course ->:HasConcept:->] {
        remove(c);
    }
    for q in [course ->:HasQuiz:-> ->:Asks:->] {
        remove(q);
    }
    for n in [course -->] {
        remove(n);
    }
    remove(course);
}
