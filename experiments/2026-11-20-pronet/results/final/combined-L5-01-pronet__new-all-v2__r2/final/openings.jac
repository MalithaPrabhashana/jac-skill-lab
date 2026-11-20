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
    clean_title: str = title.strip();
    clean_company: str = company.strip();
    clean_description: str = description.strip();
    if not clean_title or not clean_company {
        return None;
    }
    j: Job = Job(title=clean_title, company=clean_company, description=clean_description);
    root ++> j;
    return JobSummary(id=jid(j), title=j.title);
}

def:protect list_jobs() -> list[JobSummary] {
    jobs: list[Job] = [root -->][?:Job];
    sorted_jobs: list[Job] = sorted(jobs, key=lambda (j: Job) -> str { return j.title.lower(); });
    return [JobSummary(id=jid(j), title=j.title) for j in sorted_jobs];
}

def:protect get_job(job_id: str) -> JobView | None {
    j: Job | None = find_job(job_id);
    if j is None {
        return None;
    }
    return JobView(id=jid(j), title=j.title, company=j.company, description=j.description);
}
