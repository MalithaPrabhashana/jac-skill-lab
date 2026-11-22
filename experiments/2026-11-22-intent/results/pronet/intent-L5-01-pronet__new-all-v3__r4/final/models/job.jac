node Job {
    has title: str,
        company: str = "",
        description: str = "",
        skills: list[str] = [];
}

def find_job(job_id: str) -> Job | None {
    for j in [root -->][?:Job] {
        if jid(j) == job_id {
            return j;
        }
    }
    return None;
}

def:protect add_job(title: str, company: str, description: str, skills: list[str]) -> Job | None {
    if not title.strip() {
        return None;
    }
    return root ++> Job(title=title.strip(), company=company.strip(), description=description.strip(), skills=skills);
}

def:protect list_jobs -> list[Job] {
    return [root -->][?:Job];
}

def:protect get_job(job_id: str) -> Job | None {
    return find_job(job_id);
}
