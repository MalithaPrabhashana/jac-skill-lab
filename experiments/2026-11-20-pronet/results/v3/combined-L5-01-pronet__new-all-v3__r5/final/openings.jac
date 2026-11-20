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
    clean_title = title.strip();
    clean_company = company.strip();
    clean_description = description.strip();
    if clean_title == "" or clean_company == "" {
        return None;
    }
    made: Job = root ++> Job(title=clean_title, company=clean_company, description=clean_description);
    return JobSummary(id=jid(made), title=made.title);
}

def:protect list_jobs -> list[JobSummary] {
    jobs = [root -->][?:Job];
    sorted_jobs = sorted(jobs, key=lambda (j: Job) -> str { return j.title.lower(); });
    return [JobSummary(id=jid(j), title=j.title) for j in sorted_jobs];
}

def:protect get_job(job_id: str) -> JobView | None {
    for j in [root -->][?:Job] {
        if jid(j) == job_id {
            return JobView(id=jid(j), title=j.title, company=j.company, description=j.description);
        }
    }
    return None;
}
