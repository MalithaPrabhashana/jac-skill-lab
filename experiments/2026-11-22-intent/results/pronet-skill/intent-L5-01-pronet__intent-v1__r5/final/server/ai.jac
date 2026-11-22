import from jaclang.byllm.lib { Model }
import from server.models { Person, Job, Connected, Authored }
import from server.network { find_person, find_job }

glob llm = Model(model_name="gpt-4o-mini");

obj FitRating {
    has score: int;
    has reasoning: str;
}
sem FitRating.score = "Fit score from 0 to 100 for how well the person matches the job.";
sem FitRating.reasoning = "Two to three sentences explaining the score, referencing specific skills.";

def rate_fit(person_summary: str, job_summary: str) -> FitRating by llm();
sem rate_fit = "Rate how well a person's profile fits a job opening.";
sem rate_fit.person_summary = "The candidate's profile: name, headline, skills, current employer.";
sem rate_fit.job_summary = "The job opening: title, company, description, required skills.";

def answer_network_question(question: str, network_summary: str) -> str by llm();
sem answer_network_question = "Answer a question about a small professional network, using only the facts in the given summary. If the summary does not contain the answer, say so.";
sem answer_network_question.question = "The user's question about their network.";
sem answer_network_question.network_summary = "A text summary of the people, their skills, employers, connections, posts and job openings in the network.";

def person_summary_text(p: Person) -> str {
    employer = "no listed employer";
    if p.company.strip() {
        if p.title.strip() {
            employer = p.title + " at " + p.company;
        } else {
            employer = "works at " + p.company;
        }
    }
    skills_text = ", ".join(p.skills);
    if not skills_text { skills_text = "none listed"; }
    return "Name: " + p.name + ". Headline: " + p.headline + ". Skills: " + skills_text + ". Current role: " + employer + ".";
}

def job_summary_text(j: Job) -> str {
    skills_text = ", ".join(j.skills);
    if not skills_text { skills_text = "none listed"; }
    return "Title: " + j.title + " at " + j.company + ". Description: " + j.description + ". Required skills: " + skills_text + ".";
}

def:protect rate_person_for_job(person_id: str, job_id: str) -> FitRating | None {
    p = find_person(person_id);
    j = find_job(job_id);
    if p is None or j is None { return None; }
    return rate_fit(person_summary_text(p), job_summary_text(j));
}

def:protect ask_about_network(user_question: str) -> str {
    people = [root -->][?:Person];
    jobs = [root -->][?:Job];
    lines: list[str] = [];
    for p in people {
        conns = [p ->:Connected:->];
        conn_names = ", ".join([c.name for c in conns]);
        if not conn_names { conn_names = "none"; }
        posts = [p ->:Authored:->];
        post_texts = "; ".join([po.text for po in posts]);
        if not post_texts { post_texts = "none"; }
        lines.append(person_summary_text(p) + " Connections: " + conn_names + ". Posts: " + post_texts + ".");
    }
    for j in jobs {
        lines.append("Job opening - " + job_summary_text(j));
    }
    summary = "\n".join(lines);
    if not summary { summary = "The network is empty."; }
    return answer_network_question(user_question, summary);
}
