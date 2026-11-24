import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, find_person }
import from openings { Job, find_job }

obj Fit {
    has score: int,
        reasons: list[str];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";

glob fit_llm = MockLLM(outputs=[
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
    Fit(score=80, reasons=["Demo reason."]),
]);

glob ask_llm = MockLLM(outputs=[
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
    "A demo answer.",
]);

def rate_fit(
    job_title: str,
    job_company: str,
    job_description: str,
    person_name: str,
    person_headline: str,
    person_skills: list[str]
) -> Fit by fit_llm();
sem rate_fit = "Rate how well a person fits a job.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    j: Job | None = find_job(job_id);
    p: Person | None = find_person(person_id);
    if j is None or p is None {
        return None;
    }
    try {
        return rate_fit(j.title, j.company, j.description, p.name, p.headline, p.skills);
    } except OutputConversionError {
        return None;
    }
}

def:priv search_people(skill: str) -> list[str] {
    clean: str = skill.strip().lower();
    matches: list[str] = [];
    for p in [root -->][?:Person] {
        if clean in p.skills {
            matches.append(p.name);
        }
    }
    return sorted(matches, key=lambda (n: str) -> str { return n.lower(); });
}
sem search_people = "Find the names of the people in the user's network who have a skill.";

def:protect ask(question: str) -> str by ask_llm(tools=[search_people]);
sem ask = "Answer a question about the user's network.";
