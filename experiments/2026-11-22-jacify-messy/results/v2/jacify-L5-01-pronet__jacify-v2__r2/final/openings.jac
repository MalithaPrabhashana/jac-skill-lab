"""Job openings for the logged-in user."""

node Job {
    has title: str,
        company: str,
        description: str = "";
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
    t = title.strip();
    c = company.strip();
    if not t or not c {
        return None;
    }
    job = root ++> Job(title=t, company=c, description=description.strip());
    return JobSummary(id=jid(job), title=job.title);
}

def:protect list_jobs() -> list[JobSummary] {
    jobs = [root -->][?:Job];
    jobs_sorted = sorted(jobs, key=lambda (j: Job) -> str { return j.title.lower(); });
    return [JobSummary(id=jid(j), title=j.title) for j in jobs_sorted];
}

def:protect get_job(job_id: str) -> JobView | None {
    job = find_job(job_id);
    if job is None {
        return None;
    }
    return JobView(id=jid(job), title=job.title, company=job.company, description=job.description);
}
