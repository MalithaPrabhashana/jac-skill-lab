import from planner.models { Course, Assignment, DueItem }

def valid_date(s: str) -> bool {
    if len(s) != 10 or s[4] != "-" or s[7] != "-" { return False; }
    return (s[0:4] + s[5:7] + s[8:10]).isdigit();
}

def:protect add_course(name: str) -> Course | None {
    n = name.strip();
    if not n { return None; }
    for c in [root -->][?:Course] {
        if c.name.lower() == n.lower() { return None; }
    }
    return root ++> Course(name=n);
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
    c = get_course(course_id);
    t = title.strip();
    if c is None or not t or not valid_date(due.strip()) { return None; }
    return c ++> Assignment(title=t, due=due.strip());
}

def:protect course_assignments(course_id: str) -> list[Assignment] {
    c = get_course(course_id);
    if c is None { return []; }
    return [c -->][?:Assignment];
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

    can start with Root entry { visit [-->][?:Course]; }

    can course with Course entry {
        for a in [here -->][?:Assignment] {
            if not a.done {
                report DueItem(course=here.name, title=a.title, due=a.due);
            }
        }
    }
}
