impl card_of(course: Course) -> CourseCard {
    return CourseCard(
        id=jid(course),
        name=course.name,
        notes=len([course ->:HasNote:->]),
        concepts=len([course ->:HasConcept:->]),
        due=len(due_in(course, time.time())),
        mastery=mastery_of(course),
    );
}

impl course_name(typed: str) -> str {
    name = " ".join(typed.split());
    if not name or len(name) > 80 {
        raise RemoteRejected(detail="Give the course a name of 1 to 80 characters.");
    }
    return name;
}

impl overview(offset: int) -> Overview {
    return Overview(streak=my_streak(offset), courses=[card_of(c) for c in [root ->:Takes:->]]);
}

impl add_course(name: str) -> CourseCard {
    return card_of(root +>:Takes:+> Course(name=course_name(name), made=time.time()));
}

impl rename_course(course_id: str, name: str) -> CourseCard {
    course = my_course(course_id);
    course.name = course_name(name);
    return card_of(course);
}

impl delete_course(course_id: str) {
    course = my_course(course_id);
    if reading(course_id) {
        raise RemoteRejected(
            detail="Notes are still being read here. Delete the course once they're done."
        );
    }
    forget_course(course);
}
