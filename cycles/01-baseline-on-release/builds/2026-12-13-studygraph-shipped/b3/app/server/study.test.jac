def a_note(course: Course, title: str) -> Note {
    n = Note(title=title, file=File(b"x", "text/plain"), added=0.0);
    course +>:HasNote:+> n;
    return n;
}

def put(course: Course, note: Note, name: str, same_as: str = "") -> Concept {
    return merge(course, note, name, "what it is", Difficulty.EASY, "as written", same_as);
}

test "a concept two notes share is kept once, with both as sources" {
    course = root +>:Takes:+> Course(name="Bio", made=0.0);
    (one, two) = (a_note(course, "one"), a_note(course, "two"));
    atp = put(course, one, "ATP");
    assert put(course, two, "Adenosine triphosphate (ATP)") is atp;
    assert put(course, two, "The energy currency", same_as="ATP") is atp;
    assert put(course, two, "Glucose") is not atp;
    assert len([course ->:HasConcept:->]) == 2;
    assert [s.title for s in concept_card(atp).sources] == ["one", "two"];
}

test "links are kept once and prerequisites never go in a circle" {
    course = root +>:Takes:+> Course(name="Maths", made=0.0);
    n = a_note(course, "n");
    (a, b, c) = (
        put(course, n, "Limits"),
        put(course, n, "Derivatives"),
        put(course, n, "Integrals"),
    );
    assert link(a, b, LinkKind.PREREQUISITE) and link(b, c, LinkKind.PREREQUISITE);
    assert not link(a, b, LinkKind.RELATED)
        and not link(b, a, LinkKind.PART)
        and not link(a, a, LinkKind.PART);
    assert not link(c, a, LinkKind.PREREQUISITE);
    assert [x.name for x in (c spawn Foundations()).found] == ["Derivatives", "Limits"];
    assert len(links_of(course)) == 2;
}

test "a forgotten note takes only the concepts no other note has" {
    course = root +>:Takes:+> Course(name="Bio", made=0.0);
    (one, two) = (a_note(course, "one"), a_note(course, "two"));
    put(course, one, "Shared");
    put(course, two, "Shared");
    put(course, one, "Only here");
    forget_note(one);
    assert [c.name for c in [course ->:HasConcept:->]] == ["Shared"];
    assert [n.title for n in [course ->:HasNote:->]] == ["two"];
    forget_course(course);
    assert [root ->:Takes:->] == [];
}

test "due concepts come weakest first" {
    course = root +>:Takes:+> Course(name="Bio", made=0.0);
    n = a_note(course, "n");
    for (name, mastery, due) in [("later", 0.1, 99.0), ("strong", 0.9, 1.0), ("weak", 0.2, 2.0)] {
        put(course, n, name).schedule = Schedule(mastery=mastery, due=due);
    }
    assert [c.name for c in due_in(course, 10.0)] == ["weak", "strong"];
}
