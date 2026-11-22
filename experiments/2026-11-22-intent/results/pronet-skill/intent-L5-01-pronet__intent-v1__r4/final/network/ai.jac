import from jaclang.byllm.lib { Model }
import from .models { Person, JobOpening, FitRating, Connects, Authored }
import from .people { get_person }
import from .openings { get_job }

glob llm = Model(model_name="gpt-4o-mini");

def rate_fit(person_name: str, headline: str, skills: list[str], company: str, title: str,
             job_title: str, job_company: str, job_description: str, required_skills: list[str]) -> FitRating by llm();
sem rate_fit = "Rate how well this candidate fits this job opening, based on their skills and background versus the job's requirements. Give the score on a 0-100 scale as described for FitRating.score, not a 0-10 scale.";
sem rate_fit.person_name = "The candidate's name.";
sem rate_fit.headline = "The candidate's professional headline.";
sem rate_fit.skills = "The candidate's listed skills.";
sem rate_fit.company = "The candidate's current company.";
sem rate_fit.title = "The candidate's current job title.";
sem rate_fit.job_title = "The job opening's title.";
sem rate_fit.job_company = "The company offering the job.";
sem rate_fit.job_description = "The job opening's description.";
sem rate_fit.required_skills = "Skills required for the job.";

def:protect rate_person_for_job(person_id: str, job_id: str) -> FitRating | None {
    p = get_person(person_id);
    j = get_job(job_id);
    if p is None or j is None {
        return None;
    }
    return rate_fit(p.name, p.headline, p.skills, p.company, p.title,
                     j.title, j.company, j.description, j.skills);
}

def ask_ai(question: str, network_summary: str) -> str by llm();
sem ask_ai = "Answer the user's question about their professional network, using only the facts in the summary given below. If the summary does not contain the answer, say so plainly.";
sem ask_ai.question = "The user's question about their network.";
sem ask_ai.network_summary = "A text summary of the people, connections, posts and job openings in the user's network.";

def build_network_summary -> str {
    people = [root -->][?:Person];
    lines: list[str] = [];
    for p in people {
        conns = [n.name for n in [p ->:Connects:->]];
        conns_str = ", ".join(conns) if conns else "none";
        line = ("Person: " + p.name + "; headline: " + p.headline + "; skills: " +
                ", ".join(p.skills) + "; works at " + p.company + " as " + p.title +
                "; connections: " + conns_str + ".");
        lines.append(line);
    }
    for p in people {
        for post in [p ->:Authored:->] {
            lines.append("Post by " + p.name + ": " + post.content);
        }
    }
    jobs = [root -->][?:JobOpening];
    for j in jobs {
        lines.append("Job opening: " + j.title + " at " + j.company + "; requires: " +
                      ", ".join(j.skills) + "; description: " + j.description);
    }
    if not lines {
        return "The network is empty.";
    }
    return "\n".join(lines);
}

def:protect ask_network(question: str) -> str {
    if not question.strip() {
        return "";
    }
    summary = build_network_summary();
    return ask_ai(question.strip(), summary);
}
