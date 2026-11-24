import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, find_person }
import from openings { Job, find_job }

obj Fit {
    has score: int,
        reasons: list[str];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";

glob fit_llm = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."])] * 20);
glob ask_llm = MockLLM(outputs=["A demo answer."] * 20);

def rate_fit(
    job_title: str,
    company: str,
    description: str,
    person_name: str,
    headline: str,
    skills: list[str]
) -> Fit by fit_llm();
sem rate_fit = "Rate how well a person fits a job.";

def search_people(skill: str) -> list[str] {
    target = skill.strip().lower();
    matches = [p for p in [root -->][?:Person] if target in p.skills];
    return sorted(set([p.name for p in matches]), key=lambda (n: str) { n.lower(); });
}
sem search_people = "Find the names of the people in the user's network who have a skill.";
sem search_people.skill = "The skill to search for.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    job = find_job(job_id);
    if job is None {
        return None;
    }
    person = find_person(person_id);
    if person is None {
        return None;
    }
    try {
        return rate_fit(job.title, job.company, job.description, person.name, person.headline, person.skills);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str by ask_llm(tools=[search_people]);
sem ask = "Answer a question about the user's network.";
sem ask.question = "The question to answer.";
