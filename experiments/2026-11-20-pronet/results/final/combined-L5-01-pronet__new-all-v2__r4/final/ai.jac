import from jaclang.byllm.lib { MockLLM, MockToolCall, OutputConversionError }
import from store { Person, find_person }
import from openings { Job, find_job }

obj Fit {
    has score: int;
    has reasons: list[str];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";

glob fit_llm = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."]) for i in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for i in range(20)]);

def rate_fit(job: Job, person: Person) -> Fit by fit_llm();
sem rate_fit = "Rate how well a person fits a job.";
sem rate_fit.job = "The job opening: its title, company and description.";
sem rate_fit.person = "The person being considered: their name, headline and skills.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    j = find_job(job_id);
    p = find_person(person_id);
    if j is None or p is None {
        return None;
    }
    try {
        return rate_fit(j, p);
    } except OutputConversionError {
        return None;
    }
}

def search_people(skill: str) -> list[str] {
    sk = skill.strip().lower();
    people = [root -->][?:Person];
    matches = [p for p in people if sk in p.skills];
    matches = sorted(matches, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [p.name for p in matches];
}
sem search_people = "Find the names of the people in the user's network who have a skill.";

def:protect ask(question: str) -> str by ask_llm(tools=[search_people]);
sem ask = "Answer a question about the user's network.";
