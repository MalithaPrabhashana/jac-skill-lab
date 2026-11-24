import from jaclang.byllm.lib { MockLLM }
import from store { PersonSummary, add_person }
import from openings { JobSummary, add_job }
import ai;

def pid(v: PersonSummary | None) -> str {
    assert v is not None;
    return v.id;
}

def jobid(v: JobSummary | None) -> str {
    assert v is not None;
    return v.id;
}

test "unparseable fit answer returns None" {
    ada = pid(add_person("Ada", "Analyst", ["math"]));
    jid_ = jobid(add_job("Dev", "Acme", "desc"));
    ai.fit_llm = MockLLM(outputs=["not a fit" for _ in range(10)]);
    assert ai.job_fit(jid_, ada) is None;
}
