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

def find_job(job_id: str) -> Job | None {
    for j in [root -->][?:Job] {
        if jid(j) == job_id {
            return j;
        }
    }
    return None;
}

def:protect add_job(title: str, company: str, description: str) -> JobSummary | None {
    title_t = title.strip();
    company_t = company.strip();
    description_t = description.strip();
    if title_t == "" or company_t == "" {
        return None;
    }
    j = root ++> Job(title=title_t, company=company_t, description=description_t);
    return JobSummary(id=jid(j), title=j.title);
}

def:protect list_jobs() -> list[JobSummary] {
    jobs = sorted([root -->][?:Job], key=lambda (j: Job) { j.title.lower(); });
    return [JobSummary(id=jid(j), title=j.title) for j in jobs];
}

def:protect get_job(job_id: str) -> JobView | None {
    j = find_job(job_id);
    if j is None {
        return None;
    }
    return JobView(id=jid(j), title=j.title, company=j.company, description=j.description);
}
