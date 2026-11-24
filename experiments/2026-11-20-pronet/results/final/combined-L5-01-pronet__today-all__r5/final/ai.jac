"""Pronet - model-backed features: job fit and asking about the network."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, find_person }
import from openings { find_job }

obj Fit {
    has score: int;
    has reasons: list[str];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";
sem Fit.reasons = "Short reasons supporting the score.";

glob fit_llm: MockLLM = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."]) for _ in range(20)]);
glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def _rate_fit(
    job_title: str,
    job_company: str,
    job_description: str,
    person_name: str,
    person_headline: str,
    person_skills: list[str]
) -> Fit by fit_llm();
sem _rate_fit = "Rate how well a person fits a job.";
sem _rate_fit.job_title = "The job's title.";
sem _rate_fit.job_company = "The job's company.";
sem _rate_fit.job_description = "The job's description.";
sem _rate_fit.person_name = "The person's name.";
sem _rate_fit.person_headline = "The person's headline.";
sem _rate_fit.person_skills = "The person's skills.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    j = find_job(job_id);
    p = find_person(person_id);
    if j is None or p is None {
        return None;
    }
    try {
        return _rate_fit(j.title, j.company, j.description, p.name, p.headline, p.skills);
    } except OutputConversionError {
        return None;
    }
}

def search_people(skill: str) -> list[str] {
    clean = skill.strip().lower();
    names: list[str] = [];
    for p in [root -->][?:Person] {
        if clean in [s.lower() for s in p.skills] {
            names.append(p.name);
        }
    }
    names.sort(key=lambda (n: str) { n.lower(); });
    return names;
}
sem search_people = "Find the names of the people in the user's network who have a skill.";
sem search_people.skill = "The skill to search for.";

def:protect ask(question: str) -> str by ask_llm(tools=[search_people]);
sem ask = "Answer a question about the user's network.";
sem ask.question = "The question to answer.";
