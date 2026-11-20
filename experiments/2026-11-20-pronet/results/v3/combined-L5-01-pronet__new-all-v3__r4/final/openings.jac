node Job {
    has title: str,
        company: str,
        description: str;
}

obj JobSummary {
    has id: str,
        title: str;
}

obj JobView {
    has id: str,
        title: str,
        company: str,
        description: str;
}

def _find_job(job_id: str) -> Job | None {
    for j in [root -->][?:Job] {
        if jid(j) == job_id { return j; }
    }
    return None;
}

def:protect add_job(title: str, company: str, description: str) -> JobSummary | None {
    t = title.strip();
    c = company.strip();
    d = description.strip();
    if t == "" or c == "" { return None; }
    j = root ++> Job(title=t, company=c, description=d);
    return JobSummary(id=jid(j), title=j.title);
}

def:protect list_jobs() -> list[JobSummary] {
    summaries = [JobSummary(id=jid(j), title=j.title) for j in [root -->][?:Job]];
    return sorted(summaries, key=lambda (s: JobSummary) -> str { return s.title.lower(); });
}

def:protect get_job(job_id: str) -> JobView | None {
    j = _find_job(job_id);
    if j is None { return None; }
    return JobView(id=jid(j), title=j.title, company=j.company, description=j.description);
}
