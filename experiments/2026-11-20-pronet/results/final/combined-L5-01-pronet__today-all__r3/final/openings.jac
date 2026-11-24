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

def:protect add_job(title: str, company: str, description: str) -> JobSummary | None {
    clean_title = title.strip();
    clean_company = company.strip();
    clean_description = description.strip();
    if clean_title == "" or clean_company == "" {
        return None;
    }
    j = root ++> Job(title=clean_title, company=clean_company, description=clean_description);
    return JobSummary(id=jid(j), title=j.title);
}

def:protect list_jobs -> list[JobSummary] {
    jobs = [root --> ][?:Job];
    summaries = [JobSummary(id=jid(j), title=j.title) for j in jobs];
    summaries.sort(key=lambda (s: JobSummary) { s.title.lower(); });
    return summaries;
}

def:protect get_job(job_id: str) -> JobView | None {
    for j in [root --> ][?:Job] {
        if jid(j) == job_id {
            return JobView(id=jid(j), title=j.title, company=j.company, description=j.description);
        }
    }
    return None;
}
