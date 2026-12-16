impl list_courses -> list[CourseInfo] {
    cs = sorted([root --> [?:Course]], key=lambda (c: Course) -> str { c.made });
    return [course_info(c) for c in cs];
}

impl add_course(name: str) -> CourseInfo {
    clean = " ".join(name.split());
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(clean) > 80 {
        raise RemoteRejected(detail="Course names are at most 80 characters.");
    }
    c = root ++> Course(name=clean, made=now_stamp());
    return course_info(c);
}

impl rename_course(course_id: str, name: str) -> CourseInfo {
    c = my_course(course_id);
    clean = " ".join(name.split());
    if clean == "" or len(clean) > 80 {
        raise RemoteRejected(detail="Course names are 1 to 80 characters.");
    }
    c.name = clean;
    return course_info(c);
}

impl delete_course(course_id: str) -> bool {
    c = my_course(course_id);
    for q in [c ->:HasQuiz:->] {
        for qq in [q ->:Asks:->] {
            remove(qq);
        }
        remove(q);
    }
    for k in [c ->:HasConcept:->] {
        remove(k);
    }
    for n in [c ->:HasNote:->] {
        remove(n);
    }
    for ch in [c ->:HasChat:->] {
        remove(ch);
    }
    for r in [c ->:HasReport:->] {
        remove(r);
    }
    remove(c);
    return True;
}

impl get_course(course_id: str) -> CourseInfo {
    return course_info(my_course(course_id));
}
