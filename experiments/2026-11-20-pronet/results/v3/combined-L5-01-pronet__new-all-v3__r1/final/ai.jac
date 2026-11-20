import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { Person, get_person }
import from openings { get_job }

obj Fit {
    has score: int,
        reasons: list[str];
}
sem Fit.score = "From 0 to 100, how well the person fits the job.";

glob fit_llm = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."]) for _ in range(20)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(20)]);

def _fit(
    job_title: str, job_company: str, job_description: str,
    person_name: str, person_headline: str, person_skills: list[str]
) -> Fit by fit_llm();
sem _fit = "Rate how well a person fits a job.";
sem _fit.job_title = "The job's title.";
sem _fit.job_company = "The job's company.";
sem _fit.job_description = "The job's description.";
sem _fit.person_name = "The person's name.";
sem _fit.person_headline = "The person's headline.";
sem _fit.person_skills = "The person's skills.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    job = get_job(job_id);
    person = get_person(person_id);
    if job is None or person is None {
        return None;
    }
    try {
        return _fit(job.title, job.company, job.description, person.name, person.headline, person.skills);
    } except OutputConversionError {
        return None;
    }
}

def search_people(skill: str) -> list[str] {
    sk = skill.strip().lower();
    people = [root -->][?:Person];
    names = [p.name for p in people if sk in p.skills];
    return sorted(names, key=lambda (n: str) -> str { return n.lower(); });
}
sem search_people = "Find the names of the people in the user's network who have a skill.";
sem search_people.skill = "The skill to search for.";

def:protect ask(question: str) -> str by ask_llm(tools=[search_people]);
sem ask = "Answer a question about the user's network.";
sem ask.question = "The question to answer.";
