impl list_courses -> list[CourseInfo] {
    return [course_info(c) for c in my_courses()];
}

impl get_course(id: str) -> CourseInfo {
    return course_info(owned_course(id));
}

impl create_course(name: str) -> CourseInfo {
    title = clean_name(name, 80);
    if title == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    for c in my_courses() {
        if c.name.lower() == title.lower() {
            raise RemoteRejected(detail=f"You already have a course called “{c.name}”.");
        }
    }
    made = Course(name=title, created=now());
    root ++> made;
    return course_info(made);
}

impl rename_course(id: str, name: str) -> CourseInfo {
    c = owned_course(id);
    title = clean_name(name, 80);
    if title == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    c.name = title;
    return course_info(c);
}

impl delete_course(id: str) -> bool {
    remove_course(owned_course(id));
    return True;
}
