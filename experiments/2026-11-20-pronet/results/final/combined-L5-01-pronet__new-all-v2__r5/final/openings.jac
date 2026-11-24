node Job {
    has title: str;
    has company: str;
    has description: str;
}

obj JobSummary {
    has id: str;
    has title: str;
}

obj JobView {
    has id: str;
    has title: str;
    has company: str;
    has description: str;
}

def _jobs() -> list[Job] {
    return [root -->][?:Job];
}

def _find_job(job_id: str) -> Job | None {
    for j in _jobs() {
        if jid(j) == job_id {
            return j;
        }
    }
    return None;
}

def:protect add_job(title: str, company: str, description: str) -> JobSummary | None {
    ti = title.strip();
    co = company.strip();
    de = description.strip();
    if not ti or not co {
        return None;
    }
    j = root ++> Job(title=ti, company=co, description=de);
    return JobSummary(id=jid(j), title=j.title);
}

def:protect list_jobs() -> list[JobSummary] {
    jobs = sorted(_jobs(), key=lambda (j: Job) -> str { return j.title.lower(); });
    return [JobSummary(id=jid(j), title=j.title) for j in jobs];
}

def:protect get_job(job_id: str) -> JobView | None {
    j = _find_job(job_id);
    if j is None {
        return None;
    }
    return JobView(id=jid(j), title=j.title, company=j.company, description=j.description);
}
