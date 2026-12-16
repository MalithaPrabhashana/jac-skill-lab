impl list_courses -> list[CourseInfo] {
    return [course_info(c) for c in my_courses()];
}

impl create_course(name: str) -> CourseInfo {
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(clean) > 80 {
        clean = clean[:80];
    }
    c = Course(id=new_id(), name=clean, created=now());
    root ++> c;
    return course_info(c);
}

impl rename_course(course_id: str, name: str) -> CourseInfo {
    c = find_course(course_id);
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    c.name = clean[:80];
    return course_info(c);
}

impl delete_course(course_id: str) -> bool {
    c = find_course(course_id);
    purge_course(c);
    del c;
    return True;
}
