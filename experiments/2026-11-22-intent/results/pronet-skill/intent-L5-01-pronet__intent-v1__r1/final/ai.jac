import from jaclang.byllm.lib { Model, OutputConversionError }
import from store { Person, JobOpening, Connects, find_person, find_job }

obj FitRating {
    has score: int,
        reasoning: str;
}
sem FitRating.score = "Fit score from 0 (no fit at all) to 100 (perfect fit).";
sem FitRating.reasoning = "Two to three sentences explaining the score, referencing specific skills.";

glob pronet_model = Model(model_name="gpt-4o-mini");

def assess_fit(person_summary: str, job_summary: str) -> FitRating by pronet_model();
sem assess_fit = "Rate how well this candidate fits this job opening.";
sem assess_fit.person_summary = "A summary of the candidate: name, headline, skills, current role.";
sem assess_fit.job_summary = "A summary of the job opening: title, company, description.";

def answer_question(question: str, network_summary: str) -> str by pronet_model();
sem answer_question = "Answer the user's question about their professional network, using only the given network summary as context. If the summary does not contain the answer, say so.";
sem answer_question.question = "The user's question about their network.";
sem answer_question.network_summary = "A text dump of the user's network: people, their roles, skills, connections, and job openings.";

def:protect rate_fit(person_id: str, job_id: str) -> FitRating | None {
    person = find_person(person_id);
    job = find_job(job_id);
    if person is None or job is None { return None; }
    person_summary = (
        "Name: " + person.name
        + "\nHeadline: " + person.headline
        + "\nSkills: " + ", ".join(person.skills)
        + "\nCurrent role: " + person.job_title + " at " + person.company
    );
    job_summary = (
        "Title: " + job.title
        + "\nCompany: " + job.company
        + "\nDescription: " + job.description
    );
    try {
        return assess_fit(person_summary, job_summary);
    } except OutputConversionError {
        return None;
    }
}

def:protect ask_network(question: str) -> str {
    people: list[Person] = [root -->][?:Person];
    jobs: list[JobOpening] = [root -->][?:JobOpening];

    lines: list[str] = ["People:"];
    for p in people {
        conn_names: list[str] = [c.name for c in [p ->:Connects:->]];
        lines.append(
            "- " + p.name + ": headline=\"" + p.headline + "\", skills=" + ", ".join(p.skills)
            + ", role=" + p.job_title + " at " + p.company
            + ", connections=" + ", ".join(conn_names)
        );
    }
    lines.append("Job openings:");
    for j in jobs {
        lines.append("- " + j.title + " at " + j.company + ": " + j.description);
    }
    summary = "\n".join(lines);
    return answer_question(question, summary);
}
