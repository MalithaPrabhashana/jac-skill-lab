"""The two model-backed features: a job fit rating, and questions answered from the network."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import from store { q, owner, row, skills_of }
import from openings { job_row }

obj Fit {
    has score: int = 0,
        reasons: list[str] = [];
}

sem Fit.score = "From 0 to 100, how well the person fits the job.";

glob fit_llm = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."]) for _ in range(50)]);
glob ask_llm = MockLLM(outputs=["A demo answer." for _ in range(50)]);

def rate(
    job_title: str, company: str, description: str, name: str, headline: str, skills: list[str]
) -> Fit by fit_llm();

sem rate = "Rate how well a person fits a job.";

def search_people(skill: str) -> list[str] {
    k = skill.strip().lower();
    rows = q("SELECT name, skills_csv FROM people WHERE owner = ?", (owner(),));
    return sorted([r[0] for r in rows if k in skills_of(r[1])], key=lower_str);
}

def lower_str(s: str) -> str {
    return s.lower();
}

sem search_people = "Find the names of the people in the user's network who have a skill.";

def answer(question: str) -> str by ask_llm(tools=[search_people]);

sem answer = "Answer a question about the user's network.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    j = job_row(job_id);
    p = row(person_id);
    if j is None or p is None {
        return None;
    }
    try {
        return rate(j[1], j[2], j[3], p[1], p[2], skills_of(p[3]));
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return answer(question);
}
