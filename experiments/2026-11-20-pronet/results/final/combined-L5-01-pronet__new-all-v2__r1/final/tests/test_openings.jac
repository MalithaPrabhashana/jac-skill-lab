import from openings { add_job, list_jobs, get_job }

test "add_job trims and rejects empty" {
    j = add_job("  Engineer  ", " Acme ", "  build stuff  ");
    assert j is not None;
    v = get_job(j.id);
    assert v is not None;
    assert v.title == "Engineer";
    assert v.company == "Acme";
    assert v.description == "build stuff";
    assert add_job("", "Acme", "x") is None;
    assert add_job("Title", "  ", "x") is None;
}

test "list_jobs sorted by title ignoring case" {
    add_job("zeta job", "C", "");
    add_job("Alpha job", "C", "");
    titles = [j.title for j in list_jobs()];
    assert titles == sorted(titles, key=lambda (t: str) -> str { return t.lower(); });
}

test "get_job unknown returns none" {
    assert get_job("nope") is None;
}
