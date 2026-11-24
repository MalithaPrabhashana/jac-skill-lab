"""Job openings on the user's root."""

node Job {
    has title: str,
        company: str,
        description: str;
}

obj JobSummary {
    has id: str = "",
        title: str = "";
}

obj JobView {
    has id: str = "",
        title: str = "",
        company: str = "",
        description: str = "";
}

def find_job(job_id: str) -> Job | None {
    for j in [root -->][?:Job] {
        if jid(j) == job_id {
            return j;
        }
    }
    return None;
}

def title_key(j: Job) -> str {
    return j.title.lower();
}

def:protect add_job(title: str, company: str, description: str) -> JobSummary | None {
    t = title.strip();
    c = company.strip();
    if t == "" or c == "" {
        return None;
    }
    made = root ++> Job(title=t, company=c, description=description.strip());
    return JobSummary(id=jid(made), title=t);
}

def:protect list_jobs -> list[JobSummary] {
    return [JobSummary(id=jid(j), title=j.title) for j in sorted([root -->][?:Job], key=title_key)];
}

def:protect get_job(job_id: str) -> JobView | None {
    j = find_job(job_id);
    if j is None {
        return None;
    }
    return JobView(id=job_id, title=j.title, company=j.company, description=j.description);
}
