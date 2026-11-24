"""The two model features: rating a person's fit for a job, and answering questions about the network."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, find_person, all_people }
import from openings { find_job }

def:pub search_people(skill: str) -> list[str] {
    key = skill.strip().lower();
    people = sorted(all_people(), key=lambda (p: Person) -> str { return p.name.lower(); });
    return [p.name for p in people if key in p.skills];
}
sem search_people = "Find the names of the people in the user's network who have a skill.";

obj Fit {
    has score: int,
        reasons: list[str] = [];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";

glob fit_llm = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."]) for _ in range(20)]);

def rate_fit(job_title: str, company: str, description: str, name: str, headline: str, skills: list[str]) -> Fit by fit_llm();
sem rate_fit = "Rate how well a person fits a job.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    job = find_job(job_id);
    person = find_person(person_id);
    if job is None or person is None {
        return None;
    }
    result: Fit | None = None;
    try {
        result = rate_fit(job.title, job.company, job.description, person.name, person.headline, person.skills);
    } except OutputConversionError {
        return None;
    }
    return result;
}

glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def answer(question: str) -> str by ask_llm(tools=[search_people]);
sem answer = "Answer a question about the user's network.";

def:protect ask(question: str) -> str {
    return answer(question);
}
