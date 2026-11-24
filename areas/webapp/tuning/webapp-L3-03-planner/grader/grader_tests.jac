import tempfile;
import from jaclang.testing.testing { JacTestClient }
import from planner.models { Course, Assignment, DueItem }
import from planner.api {
    add_course, list_courses, get_course, add_assignment,
    course_assignments, set_done, OpenWork
}

def course_id(name: str) -> str {
    c = add_course(name);
    assert c is not None;
    if c is None { return ""; }
    return jid(c);
}

def open_work() -> list[DueItem] {
    return (root spawn OpenWork()).reports;
}

test "add course trims and lists in order" {
    add_course("  Math ");
    add_course("Art");
    assert [c.name for c in list_courses()] == ["Math", "Art"];
}

test "blank and duplicate courses are refused" {
    add_course("Math");
    assert add_course("   ") is None;
    assert add_course("math") is None;
    assert add_course(" MATH ") is None;
    assert len(list_courses()) == 1;
}

test "get course by id" {
    cid = course_id("Math");
    c = get_course(cid);
    assert c is not None;
    if c is not None { assert c.name == "Math"; }
    assert get_course("nope") is None;
}

test "add assignment to a course" {
    cid = course_id("Math");
    a = add_assignment(cid, " Homework 1 ", "2026-12-01");
    assert a is not None;
    if a is not None {
        assert a.title == "Homework 1";
        assert a.due == "2026-12-01";
        assert a.done == False;
    }
    assert [x.title for x in course_assignments(cid)] == ["Homework 1"];
}

test "assignments stay with their own course" {
    m = course_id("Math");
    b = course_id("Bio");
    add_assignment(m, "HW", "2026-12-01");
    add_assignment(b, "Lab", "2026-12-02");
    add_assignment(b, "Quiz", "2026-12-03");
    assert [x.title for x in course_assignments(m)] == ["HW"];
    assert [x.title for x in course_assignments(b)] == ["Lab", "Quiz"];
    assert course_assignments("nope") == [];
}

test "bad assignments are refused" {
    cid = course_id("Math");
    assert add_assignment("nope", "HW", "2026-12-01") is None;
    assert add_assignment(cid, "  ", "2026-12-01") is None;
    assert add_assignment(cid, "HW", "next week") is None;
    assert add_assignment(cid, "HW", "2026-1-01") is None;
    assert add_assignment(cid, "HW", "2026/12/01") is None;
    assert course_assignments(cid) == [];
}

test "set done by id" {
    cid = course_id("Math");
    a = add_assignment(cid, "HW", "2026-12-01");
    add_assignment(cid, "Quiz", "2026-12-05");
    assert a is not None;
    if a is not None {
        assert set_done(jid(a), True) == True;
        done = {x.title: x.done for x in course_assignments(cid)};
        assert done == {"HW": True, "Quiz": False};
        assert set_done(jid(a), False) == True;
        assert [x.done for x in course_assignments(cid)] == [False, False];
    }
    assert set_done("nope", True) == False;
}

test "open work reports open assignments with their course" {
    m = course_id("Math");
    b = course_id("Bio");
    a = add_assignment(m, "HW", "2026-12-01");
    add_assignment(b, "Lab", "2026-12-02");
    if a is not None { set_done(jid(a), True); }
    items = open_work();
    assert len(items) == 1;
    assert items[0].course == "Bio";
    assert items[0].title == "Lab";
    assert items[0].due == "2026-12-02";
}

test "open work is empty without courses" {
    assert len(open_work()) == 0;
}

test "each user has their own courses" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        client.register_user("erin", "Pl4n-my-term-3");
        assert client.post("/function/add_course", json={"name": "Math"}).ok;
        assert len(client.post("/function/list_courses", json={}).json()["data"]["result"]) == 1;
        client.register_user("finn", "Pl4n-my-term-4");
        assert len(client.post("/function/list_courses", json={}).json()["data"]["result"]) == 0;
        assert len(client.post("/walker/OpenWork", json={}).json()["data"]["reports"]) == 0;
    } finally {
        client.close();
    }
}

test "endpoints need a login" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        assert client.post("/function/list_courses", json={}).status_code == 401;
        assert client.post("/walker/OpenWork", json={}).status_code == 401;
    } finally {
        client.close();
    }
}
