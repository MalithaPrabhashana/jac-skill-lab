import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person }
import from openings { Job }

obj Fit {
    has score: int,
        reasons: list[str];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";

glob fit_llm = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."]) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def:priv find_person(person_id: str) -> Person | None {
    for p in [root -->][?:Person] {
        if jid(p) == person_id {
            return p;
        }
    }
    return None;
}

def:priv find_job(job_id: str) -> Job | None {
    for j in [root -->][?:Job] {
        if jid(j) == job_id {
            return j;
        }
    }
    return None;
}

def rate_fit(
    job_title: str, job_company: str, job_description: str,
    person_name: str, person_headline: str, person_skills: list[str]
) -> Fit by fit_llm();
sem rate_fit = "Rate how well a person fits a job.";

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

def:priv search_people(skill: str) -> list[str] {
    clean_skill = skill.strip().lower();
    result: list[str] = [];
    for p in [root -->][?:Person] {
        if clean_skill in p.skills {
            result.append(p.name);
        }
    }
    return sorted(result, key=lambda (n: str) -> str { return n.lower(); });
}
sem search_people = "Find the names of the people in the user's network who have a skill.";

def:protect ask(question: str) -> str by ask_llm(tools=[search_people]);
sem ask = "Answer a question about the user's network.";
