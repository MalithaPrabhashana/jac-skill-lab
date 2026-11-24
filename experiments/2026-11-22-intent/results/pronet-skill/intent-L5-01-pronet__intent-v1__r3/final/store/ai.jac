import from jaclang.byllm.lib { Model }
import from .people { Person, get_person, list_people, connections_of }
import from .jobs { JobOpening, get_job, list_jobs }

glob llm = Model(model_name="gpt-4o-mini");

obj FitRating {
    has score: int;
    has reasoning: str;
}
sem FitRating.score = "A fit score from 0 (no fit) to 100 (perfect fit).";
sem FitRating.reasoning = "A short 1-2 sentence explanation of the score.";

def rate_fit(person_summary: str, job_summary: str) -> FitRating by llm();
sem rate_fit = "Rate how well the person fits the job opening, based only on the given summaries.";
sem rate_fit.person_summary = "The person's profile: name, headline, skills, employer.";
sem rate_fit.job_summary = "The job opening: title, company, description.";

def:protect rate_person_for_job(person_id: str, job_id: str) -> FitRating | None {
    p = get_person(person_id);
    j = get_job(job_id);
    if p is None or j is None {
        return None;
    }
    person_summary = "Name: " + p.name + "; Headline: " + p.headline + "; Skills: " + ", ".join(p.skills) + "; Company: " + p.company;
    job_summary = "Title: " + j.title + "; Company: " + j.company + "; Description: " + j.description;
    return rate_fit(person_summary, job_summary);
}

def answer_question(question: str, network_summary: str) -> str by llm();
sem answer_question = "Answer the question about the user's professional network, using only the given summary. If the answer is not in the summary, say you don't know.";
sem answer_question.question = "The user's question.";
sem answer_question.network_summary = "A summary of the people, their connections, and job openings in the network.";

def:protect ask_about_network(question: str) -> str {
    people = list_people();
    jobs = list_jobs();
    lines: list[str] = [];
    for p in people {
        conns = connections_of(jid(p));
        conn_names = ", ".join([c.name for c in conns]);
        lines.append("- " + p.name + ": headline '" + p.headline + "', skills [" + ", ".join(p.skills) + "], works at '" + p.company + "', connected to: [" + conn_names + "]");
    }
    job_lines: list[str] = [];
    for j in jobs {
        job_lines.append("- " + j.title + " at " + j.company + ": " + j.description);
    }
    summary = "People:\n" + "\n".join(lines) + "\n\nJob openings:\n" + "\n".join(job_lines);
    return answer_question(question, summary);
}
