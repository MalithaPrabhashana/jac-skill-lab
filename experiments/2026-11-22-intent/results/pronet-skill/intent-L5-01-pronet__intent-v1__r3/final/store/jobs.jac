node JobOpening {
    has title: str;
    has company: str;
    has description: str;
}

def:protect add_job(title: str, company: str, description: str) -> JobOpening | None {
    if not title.strip() {
        return None;
    }
    return root ++> JobOpening(title=title.strip(), company=company.strip(), description=description.strip());
}

def:protect list_jobs -> list[JobOpening] {
    return [root -->][?:JobOpening];
}

def:protect get_job(job_id: str) -> JobOpening | None {
    for j in [root -->][?:JobOpening] {
        if jid(j) == job_id {
            return j;
        }
    }
    return None;
}
