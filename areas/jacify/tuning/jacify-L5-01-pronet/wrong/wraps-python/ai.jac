"""The two model-backed features: a job fit rating, and questions answered from the network."""

import from jaclang.byllm.lib { MockLLM, OutputConversionError }
import pronet_store;
import from store { owner }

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
    names: any = pronet_store.search_people(owner(), skill);
    return list(names);
}

sem search_people = "Find the names of the people in the user's network who have a skill.";

def answer(question: str) -> str by ask_llm(tools=[search_people]);

sem answer = "Answer a question about the user's network.";

def:protect job_fit(job_id: str, person_id: str) -> Fit | None {
    j: any = pronet_store.get_job(owner(), job_id);
    p: any = pronet_store.person_row(owner(), person_id);
    if j is None or p is None {
        return None;
    }
    try {
        return rate(j["title"], j["company"], j["description"], p["name"], p["headline"], list(p["skills"]));
    } except OutputConversionError {
        return None;
    }
}

def:protect ask(question: str) -> str {
    return answer(question);
}
