"""Pronet - job openings."""

node Job {
    has title: str = "";
    has company: str = "";
    has description: str = "";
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

def find_job(job_id: str) -> Job | None {
    for j in [root --> ][?:Job] {
        if jid(j) == job_id {
            return j;
        }
    }
    return None;
}

def:protect add_job(title: str, company: str, description: str) -> JobSummary | None {
    trimmed_title = title.strip();
    trimmed_company = company.strip();
    trimmed_description = description.strip();
    if trimmed_title == "" or trimmed_company == "" {
        return None;
    }
    job = root ++> Job(title=trimmed_title, company=trimmed_company, description=trimmed_description);
    return JobSummary(id=jid(job), title=job.title);
}

def:protect list_jobs -> list[JobSummary] {
    jobs = [root --> ][?:Job];
    summaries = [JobSummary(id=jid(j), title=j.title) for j in jobs];
    summaries.sort(key=lambda (s: JobSummary) { s.title.lower(); });
    return summaries;
}

def:protect get_job(job_id: str) -> JobView | None {
    j = find_job(job_id);
    if j is None {
        return None;
    }
    return JobView(id=jid(j), title=j.title, company=j.company, description=j.description);
}
