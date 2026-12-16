impl card(course: Course) -> CourseCard {
    return CourseCard(
        id=jid(course),
        name=course.name,
        notes=len([course ->:HasNote:->]),
        concepts=len(concepts_of(course)),
        due=len(due_now(course)),
        mastery=course_mastery(course),
    );
}

impl list_courses -> list[CourseCard] {
    return [card(course) for course in my_courses()];
}

impl create_course(name: str) -> CourseCard {
    kept = required(name, "A course name", 80);
    course = Course(name=kept, created=time.time());
    root +>:Studies:+> course;
    return card(course);
}

impl rename_course(course_id: str, name: str) -> CourseCard {
    course = my_course(course_id);
    course.name = required(name, "A course name", 80);
    return card(course);
}

impl delete_course(course_id: str) {
    course = my_course(course_id);
    for part in [course -->] {
        remove(part);
    }
    remove(course);
}

impl open_course(course_id: str) -> CourseCard {
    return card(my_course(course_id));
}
