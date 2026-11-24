import time;
import from .models { JobOpening }

def:protect add_job(title: str, company: str, description: str, skills_csv: str) -> JobOpening | None {
    if not title.strip() {
        return None;
    }
    skills: list[str] = [s.strip() for s in skills_csv.split(",") if s.strip()];
    return root ++> JobOpening(title=title.strip(), company=company.strip(),
                                description=description.strip(), skills=skills,
                                posted_ts=int(time.time() * 1000));
}

def:protect list_jobs -> list[JobOpening] {
    return sorted([root -->][?:JobOpening], key=lambda (j: JobOpening) -> int { return -j.posted_ts; });
}

def get_job(job_id: str) -> JobOpening | None {
    for j in [root -->][?:JobOpening] {
        if jid(j) == job_id {
            return j;
        }
    }
    return None;
}
