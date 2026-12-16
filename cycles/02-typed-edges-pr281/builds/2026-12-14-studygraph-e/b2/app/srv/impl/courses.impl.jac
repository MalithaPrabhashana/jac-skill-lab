impl course_view(c: Course) -> CourseView {
    concepts = [c ->:HasConcept:->];
    t = now();
    due = len([k for k in concepts if k.due <= t]);
    mastery = sum([k.mastery for k in concepts]) / len(concepts) if concepts else 0.0;
    return CourseView(
        id=jid(c),
        name=c.name,
        note_count=len([c ->:HasNote:->]),
        concept_count=len(concepts),
        due_count=due,
        mastery=round(mastery, 3),
    );
}

impl list_courses -> list[CourseView] {
    found = [root --> [?:Course]];
    ordered = sorted(found, key=lambda (c: Course) -> float { c.created });
    return [course_view(c) for c in ordered];
}

impl create_course(name: str) -> CourseView {
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(clean) > 80 {
        raise RemoteRejected(detail="Keep the course name under 80 characters.");
    }
    c = root ++> Course(name=clean, created=now());
    return course_view(c);
}

impl get_course(course_id: str) -> CourseView {
    return course_view(my_course(course_id));
}

impl rename_course(course_id: str, name: str) -> CourseView {
    c = my_course(course_id);
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    c.name = clean[:80];
    return course_view(c);
}

impl delete_course(course_id: str) -> bool {
    c = my_course(course_id);
    for q in [c ->:HasQuiz:->] {
        for item in [q ->:Asks:->] {
            remove(item);
        }
        remove(q);
    }
    for k in [c ->:HasConcept:->] {
        remove(k);
    }
    for n in [c ->:HasNote:->] {
        remove(n);
    }
    for m in [c ->:HasMsg:->] {
        remove(m);
    }
    remove(c);
    return True;
}
