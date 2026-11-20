import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, person_by_id }
import from openings { get_job }

obj Fit {
    has score: int;
    has reasons: list[str];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";
sem Fit.reasons = "Short reasons supporting the score.";

glob fit_llm: MockLLM = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."])] * 20);

def _rate_fit(
    job_title: str, job_company: str, job_description: str,
    person_name: str, person_headline: str, person_skills: list[str]
) -> Fit by fit_llm();
sem _rate_fit = "Rate how well a person fits a job.";
sem _rate_fit.job_title = "The job's title.";
sem _rate_fit.job_company = "The company offering the job.";
sem _rate_fit.job_description = "The job's description.";
sem _rate_fit.person_name = "The candidate's name.";
sem _rate_fit.person_headline = "The candidate's professional headline.";
sem _rate_fit.person_skills = "The candidate's skills.";

glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer."] * 20);

def search_people(skill: str) -> list[str] {
    lowered = skill.strip().lower();
    matches: list[str] = [];
    for p in [root -->][?:Person] {
        skills_lower = [s.lower() for s in p.skills];
        if lowered in skills_lower {
            matches.append(p.name);
        }
    }
    return sorted(matches, key=lambda (n: str) { n.lower(); });
}
sem search_people = "Find the names of the people in the user's network who have a skill.";
sem search_people.skill = "The skill to search for.";

def _answer(question: str) -> str by ask_llm(tools=[search_people]);
sem _answer = "Answer a question about the user's network.";
sem _answer.question = "The question to answer.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    job = get_job(job_id);
    person = person_by_id(person_id);
    if job is None or person is None {
        return None;
    }
    try {
        return _rate_fit(
            job.title, job.company, job.description,
            person.name, person.headline, person.skills
        );
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return _answer(question);
}
