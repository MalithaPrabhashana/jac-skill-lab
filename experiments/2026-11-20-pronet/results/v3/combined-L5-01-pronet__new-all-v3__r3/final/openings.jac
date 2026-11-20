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
    d = description.strip();
    if not t or not c {
        return None;
    }
    job = Job(title=t, company=c, description=d);
    root ++> job;
    return JobSummary(id=jid(job), title=job.title);
}

def:protect list_jobs -> list[JobSummary] {
    jobs = [root -->][?:Job];
    summaries = [JobSummary(id=jid(j), title=j.title) for j in jobs];
    return sorted(summaries, key=lambda (s: JobSummary) -> str { return s.title.lower(); });
}

def:protect get_job(job_id: str) -> JobView | None {
    j = find_job(job_id);
    if j is None {
        return None;
    }
    return JobView(id=jid(j), title=j.title, company=j.company, description=j.description);
}
