"""The two model features: rating a person's fit for a job, and answering a
question about the network (which may look up people by skill)."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, find_person }
import from openings { Job, find_job }

obj Fit {
    has score: int,
        reasons: list[str] = [];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";

glob fit_llm = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."]) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def:pub search_people(skill: str) -> list[str] {
    key = skill.strip().lower();
    matched = [p for p in [root -->][?:Person] if key in p.skills];
    ranked = sorted(matched, key=lambda (p: Person) -> str { return p.name.lower(); });
    return [p.name for p in ranked];
}
sem search_people = "Find the names of the people in the user's network who have a skill.";
sem search_people.skill = "The skill to look for.";

def rate_fit(
    job_title: str,
    company: str,
    description: str,
    person_name: str,
    headline: str,
    skills: list[str],
) -> Fit by fit_llm();
sem rate_fit = "Rate how well a person fits a job.";

def chat_ask(question: str) -> str by ask_llm(tools=[search_people]);
sem chat_ask = "Answer a question about the user's network.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    job = find_job(job_id);
    person = find_person(person_id);
    if job is None or person is None {
        return None;
    }
    try {
        return rate_fit(job.title, job.company, job.description, person.name, person.headline, person.skills);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return chat_ask(question);
}
