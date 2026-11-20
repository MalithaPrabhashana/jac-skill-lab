import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, get_person }
import from openings { Job, get_job }

obj Fit {
    has score: int,
        reasons: list[str];
}

sem Fit.score = "From 0 to 100, how well the person fits the job.";

glob fit_llm = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."]) for i in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for i in range(20)]);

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
    job = get_job(job_id);
    person = get_person(person_id);
    if job is None or person is None {
        return None;
    }
    try {
        return rate_fit(
            job.title,
            job.company,
            job.description,
            person.name,
            person.headline,
            person.skills
        );
    } except OutputConversionError {
        return None;
    }
}

def search_people(skill: str) -> list[str] {
    clean_skill = skill.strip().lower();
    matches: list[str] = [];
    for p in [root -->][?:Person] {
        lowered = [s.lower() for s in p.skills];
        if clean_skill in lowered {
            matches.append(p.name);
        }
    }
    return sorted(matches, key=lambda (n: str) -> str { return n.lower(); });
}
sem search_people = "Find the names of the people in the user's network who have a skill.";

def:protect ask(question: str) -> str by ask_llm(tools=[search_people]);
sem ask = "Answer a question about the user's network.";
