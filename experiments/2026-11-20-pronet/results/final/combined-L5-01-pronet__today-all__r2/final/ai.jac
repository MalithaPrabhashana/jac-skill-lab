"""Pronet - the AI features: job fit scoring and network Q&A."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person }
import from openings { Job }

obj Fit {
    has score: int;
    has reasons: list[str];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";
sem Fit.reasons = "Short reasons supporting the score.";

glob fit_llm: MockLLM = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."]) for _ in range(20)]);
glob ask_llm: MockLLM = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def find_job(job_id: str) -> Job | None {
    for j in [root --> ][?:Job] {
        if jid(j) == job_id {
            return j;
        }
    }
    return None;
}

def find_person(person_id: str) -> Person | None {
    for p in [root --> ][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def rate_fit(
    job_title: str,
    job_company: str,
    job_description: str,
    person_name: str,
    person_headline: str,
    person_skills: list[str]
) -> Fit by fit_llm();
sem rate_fit = "Rate how well a person fits a job.";
sem rate_fit.job_title = "The job's title.";
sem rate_fit.job_company = "The job's company.";
sem rate_fit.job_description = "The job's description.";
sem rate_fit.person_name = "The person's name.";
sem rate_fit.person_headline = "The person's headline.";
sem rate_fit.person_skills = "The person's skills.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    job = find_job(job_id);
    person = find_person(person_id);
    if job is None or person is None {
        return None;
    }
    try {
        return rate_fit(
            job.title, job.company, job.description,
            person.name, person.headline, person.skills
        );
    } except OutputConversionError {
        return None;
    }
}

def search_people(skill: str) -> list[str] {
    target = skill.strip().lower();
    names: list[str] = [];
    for p in [root --> ][?:Person] {
        if target in p.skills {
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
sem ask.question = "The question to ask.";
