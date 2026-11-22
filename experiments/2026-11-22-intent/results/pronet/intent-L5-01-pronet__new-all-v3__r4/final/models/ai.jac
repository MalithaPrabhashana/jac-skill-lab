import from jaclang.byllm.lib { Model }
import from .person { Person, find_person }
import from .job { Job, find_job }
import from .edges { get_connections }
import from .post { get_posts }

obj FitRating {
    has score: int,
        rationale: str;
}
sem FitRating.score = "Fit score from 0 to 100, where 100 is a perfect match.";
sem FitRating.rationale = "One or two sentence explanation of the score, mentioning matching or missing skills.";

glob llm = Model(model_name="gpt-4o-mini");

def compute_fit(
    person_name: str, headline: str, company: str, skills: list[str],
    job_title: str, job_company: str, job_description: str, job_skills: list[str]
) -> FitRating by llm();
sem compute_fit = "Rate how well this candidate's profile fits the job opening.";
sem compute_fit.person_name = "The candidate's name.";
sem compute_fit.headline = "The candidate's professional headline.";
sem compute_fit.company = "Where the candidate currently works.";
sem compute_fit.skills = "The candidate's skills.";
sem compute_fit.job_title = "The job title.";
sem compute_fit.job_company = "The company hiring for the job.";
sem compute_fit.job_description = "The job description.";
sem compute_fit.job_skills = "Skills required for the job.";

def:protect rate_fit(person_id: str, job_id: str) -> FitRating | None {
    p = find_person(person_id);
    j = find_job(job_id);
    if p is None or j is None {
        return None;
    }
    return compute_fit(p.name, p.headline, p.company, p.skills, j.title, j.company, j.description, j.skills);
}

def list_people_tool() -> list[str] {
    return [p.name + " (" + p.headline + ", works at " + p.company + ")" for p in [root -->][?:Person]];
}
sem list_people_tool = "List everyone in the network with their headline and employer.";

def person_info_tool(name: str) -> str {
    for p in [root -->][?:Person] {
        if p.name.lower() == name.lower().strip() {
            conns = [c.name for c in get_connections(p)];
            posts = [post.text for post in get_posts(p)];
            return "Name: " + p.name + "; Headline: " + p.headline + "; Company: " + p.company + "; Skills: " + ", ".join(p.skills) + "; Connections: " + ", ".join(conns) + "; Posts: " + " | ".join(posts);
        }
    }
    return "No person found with that name.";
}
sem person_info_tool = "Look up a person's headline, company, skills, connections and posts by their exact name.";
sem person_info_tool.name = "The person's name.";

def list_jobs_tool() -> list[str] {
    return [j.title + " at " + j.company + " (skills: " + ", ".join(j.skills) + ")" for j in [root -->][?:Job]];
}
sem list_jobs_tool = "List all open job postings with their required skills.";

def:protect ask_network(question: str) -> str by llm(tools=[list_people_tool, person_info_tool, list_jobs_tool]);
sem ask_network = "Answer the user's question about their professional network (people, connections, skills, jobs) using the tools to look up facts. If the tools do not have the answer, say so plainly.";
sem ask_network.question = "The user's question about their network.";
