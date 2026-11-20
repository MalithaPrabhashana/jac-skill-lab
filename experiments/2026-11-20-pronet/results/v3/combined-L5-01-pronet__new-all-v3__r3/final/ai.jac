import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, find_person }
import from openings { Job, find_job }

obj Fit {
    has score: int;
    has reasons: list[str];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";

glob fit_llm = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."]) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def rate_fit(job: Job, person: Person) -> Fit by fit_llm();
sem rate_fit = "Rate how well a person fits a job.";
sem rate_fit.job = "The job's title, company and description.";
sem rate_fit.person = "The person's name, headline and skills.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    job = find_job(job_id);
    person = find_person(person_id);
    if job is None or person is None {
        return None;
    }
    try {
        return rate_fit(job, person);
    } except OutputConversionError {
        return None;
    }
}

def search_people(skill: str) -> list[str] {
    sk = skill.strip().lower();
    names: list[str] = [];
    for p in [root -->][?:Person] {
        skills_lower = [s.lower() for s in p.skills];
        if sk in skills_lower {
            names.append(p.name);
        }
    }
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}
sem search_people = "Find the names of the people in the user's network who have a skill.";

def:protect ask(question: str) -> str by ask_llm(tools=[search_people]);
sem ask = "Answer a question about the user's network.";
