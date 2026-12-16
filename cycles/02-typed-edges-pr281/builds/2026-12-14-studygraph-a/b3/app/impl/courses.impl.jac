impl clean_name(name: str) -> str {
    cleaned = " ".join(name.split());
    if cleaned == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    if len(cleaned) > 80 {
        raise RemoteRejected(detail="Keep the course name under 80 characters.");
    }
    return cleaned;
}

impl list_courses -> list[CourseView] {
    return [course_view(c) for c in my_courses()];
}

impl get_course(id: str) -> CourseView {
    return course_view(my_course(id));
}

impl create_course(name: str) -> CourseView {
    made = Course(name=clean_name(name), created=now_iso());
    root ++> made;
    return course_view(made);
}

impl rename_course(id: str, name: str) -> CourseView {
    c = my_course(id);
    c.name = clean_name(name);
    return course_view(c);
}

impl delete_course(id: str) -> bool {
    c = my_course(id);
    for n in course_notes(c) {
        remove(n);
    }
    remove(c);
    return True;
}
