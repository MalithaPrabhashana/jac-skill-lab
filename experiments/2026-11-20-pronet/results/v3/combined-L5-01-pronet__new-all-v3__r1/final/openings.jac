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

def:protect add_job(title: str, company: str, description: str) -> JobSummary | None {
    t = title.strip();
    c = company.strip();
    d = description.strip();
    if not t or not c {
        return None;
    }
    j = root ++> Job(title=t, company=c, description=d);
    return JobSummary(id=jid(j), title=j.title);
}

def:protect list_jobs -> list[JobSummary] {
    jobs = [root -->][?:Job];
    return sorted(
        [JobSummary(id=jid(j), title=j.title) for j in jobs],
        key=lambda (js: JobSummary) -> str { return js.title.lower(); }
    );
}

def:protect get_job(job_id: str) -> JobView | None {
    for j in [root -->][?:Job] {
        if jid(j) == job_id {
            return JobView(id=jid(j), title=j.title, company=j.company, description=j.description);
        }
    }
    return None;
}
