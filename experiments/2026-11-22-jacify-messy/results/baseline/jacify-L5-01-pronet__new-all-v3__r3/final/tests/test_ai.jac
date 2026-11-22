import from store { PersonSummary, add_person }
import from openings { JobSummary, add_job }
import from ai { Fit, job_fit, ask, search_people }

def pid(v: PersonSummary | None) -> str {
    assert v is not None;
    return v.id;
}

def jobid(v: JobSummary | None) -> str {
    assert v is not None;
    return v.id;
}

test "fit and ask demo mode" {
    ada = pid(add_person("Ada", "Analyst", ["math"]));
    jid_ = jobid(add_job("Dev", "Acme", "desc"));

    fit: Fit | None = job_fit(jid_, ada);
    assert fit is not None;
    assert fit.score == 80;
    assert fit.reasons == ["Demo reason."];

    assert job_fit(jid_, "999") is None;
    assert job_fit("999", ada) is None;

    answer = ask("who do I know?");
    assert answer == "A demo answer.";
}

test "search people" {
    add_person("Zoe", "", ["Pelican"]);
    add_person("adam", "", ["pelican", "x"]);
    assert search_people("PELICAN") == ["adam", "Zoe"];
}
