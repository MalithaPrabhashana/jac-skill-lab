impl clean_name(name: str) -> str {
    cleaned = " ".join(name.split());
    if cleaned == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(cleaned) > 80 {
        raise RemoteRejected(detail="A course name is at most 80 characters.");
    }
    return cleaned;
}

impl list_courses -> list[CourseInfo] {
    courses = sorted([root --> [?:Course]], key=lambda (c: Course) -> float { c.created });
    return [course_info(c) for c in courses];
}

impl create_course(name: str) -> CourseInfo {
    made = Course(name=clean_name(name), created=now());
    root ++> made;
    return course_info(made);
}

impl rename_course(course_id: str, name: str) -> CourseInfo {
    course = my_course(course_id);
    course.name = clean_name(name);
    return course_info(course);
}

impl delete_course(course_id: str) -> bool {
    course = my_course(course_id);
    for c in [course ->:HasConcept:->] {
        remove(c);
    }
    for n in [course ->:HasNote:->] {
        remove(n);
    }
    for q in [course ->:HasQuiz:->] {
        remove(q);
    }
    for m in [course ->:HasMsg:->] {
        remove(m);
    }
    for s in [course ->:HasSummary:->] {
        remove(s);
    }
    remove(course);
    return True;
}
