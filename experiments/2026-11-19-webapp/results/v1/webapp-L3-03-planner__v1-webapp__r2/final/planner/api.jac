import from .models { Course, Assignment, DueItem }

def is_valid_date(s: str) -> bool {
    if len(s) != 10 { return False; }
    parts = s.split("-");
    if len(parts) != 3 { return False; }
    if len(parts[0]) != 4 or len(parts[1]) != 2 or len(parts[2]) != 2 { return False; }
    for p in parts {
        if not p.isdigit() { return False; }
    }
    return True;
}

def:protect add_course(name: str) -> Course | None {
    trimmed = name.strip();
    if not trimmed { return None; }
    existing = [root -->][?:Course];
    for c in existing {
        if c.name.lower() == trimmed.lower() { return None; }
    }
    return root ++> Course(name=trimmed);
}

def:protect list_courses -> list[Course] {
    return [root -->][?:Course];
}

def:protect get_course(course_id: str) -> Course | None {
    for c in [root -->][?:Course] {
        if jid(c) == course_id { return c; }
    }
    return None;
}

def:protect add_assignment(course_id: str, title: str, due: str) -> Assignment | None {
    course: Course | None = None;
    for c in [root -->][?:Course] {
        if jid(c) == course_id { course = c; }
    }
    if course is None { return None; }
    trimmed_title = title.strip();
    trimmed_due = due.strip();
    if not trimmed_title { return None; }
    if not is_valid_date(trimmed_due) { return None; }
    return course ++> Assignment(title=trimmed_title, due=trimmed_due);
}

def:protect course_assignments(course_id: str) -> list[Assignment] {
    course: Course | None = None;
    for c in [root -->][?:Course] {
        if jid(c) == course_id { course = c; }
    }
    if course is None { return []; }
    return [course -->][?:Assignment];
}

def:protect set_done(assignment_id: str, done: bool) -> bool {
    for c in [root -->][?:Course] {
        for a in [c -->][?:Assignment] {
            if jid(a) == assignment_id {
                a.done = done;
                return True;
            }
        }
    }
    return False;
}

walker:protect OpenWork {
    has reports: list[DueItem] = [];

    can start with Root entry {
        for c in [-->][?:Course] {
            for a in [c -->][?:Assignment] {
                if not a.done {
                    report DueItem(course=c.name, title=a.title, due=a.due);
                }
            }
        }
    }
}
