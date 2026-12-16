impl whoami -> str {
    return caller();
}

impl list_courses -> list[CourseInfo] {
    courses = sorted(my_courses(), key=lambda (c: Course) -> float { c.created });
    return [course_info(c) for c in courses];
}

impl get_course(course_id: str) -> CourseInfo {
    return course_info(find_course(course_id));
}

impl create_course(name: str) -> CourseInfo {
    clean = " ".join(name.split());
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(clean) > 80 {
        clean = clean[:80];
    }
    c = Course(name=clean, created=now());
    root ++> c;
    return course_info(c);
}

impl rename_course(course_id: str, name: str) -> CourseInfo {
    c = find_course(course_id);
    clean = " ".join(name.split());
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    c.name = clean[:80];
    return course_info(c);
}

impl delete_course(course_id: str) -> bool {
    c = find_course(course_id);
    for n in [c -->] {
        remove(n);
    }
    remove(c);
    return True;
}
