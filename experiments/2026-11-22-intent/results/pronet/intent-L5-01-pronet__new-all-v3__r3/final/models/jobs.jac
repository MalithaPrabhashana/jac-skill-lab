import from jaclang.byllm.lib { Model }
import from models.person { Person, find_person }

node JobOpening {
    has title: str;
    has company: str = "";
    has description: str = "";
    has skills: list[str] = [];
}

def find_job(job_id: str) -> JobOpening | None {
    for j in [root -->][?:JobOpening] {
        if jid(j) == job_id { return j; }
    }
    return None;
}

def:protect add_job(title: str, company: str, description: str, skills: list[str]) -> JobOpening | None {
    if not title.strip() { return None; }
    return root ++> JobOpening(title=title.strip(), company=company.strip(), description=description.strip(), skills=skills);
}

def:protect list_jobs() -> list[JobOpening] {
    return [root -->][?:JobOpening];
}

def:protect get_job(job_id: str) -> JobOpening | None {
    return find_job(job_id);
}

obj FitRating {
    has score: int;
    has rationale: str;
}
sem FitRating.score = "Overall fit score from 0 (poor fit) to 100 (excellent fit).";
sem FitRating.rationale = "Two or three sentences explaining the score, referencing specific matching or missing skills.";

glob llm = Model(model_name="gpt-4o-mini");

def _rate_fit(person_name: str, headline: str, skills: list[str], job_title: str, job_company: str, job_description: str, job_skills: list[str]) -> FitRating by llm();
sem _rate_fit = "Rate how well this candidate fits this job opening.";
sem _rate_fit.person_name = "The candidate's name.";
sem _rate_fit.headline = "The candidate's professional headline.";
sem _rate_fit.skills = "The candidate's listed skills.";
sem _rate_fit.job_title = "The job opening's title.";
sem _rate_fit.job_company = "The company offering the job.";
sem _rate_fit.job_description = "The job opening's description.";
sem _rate_fit.job_skills = "Skills required for the job.";

def:protect rate_fit(person_id: str, job_id: str) -> FitRating | None {
    p: Person | None = find_person(person_id);
    j: JobOpening | None = find_job(job_id);
    if p is None or j is None { return None; }
    return _rate_fit(p.name, p.headline, p.skills, j.title, j.company, j.description, j.skills);
}
