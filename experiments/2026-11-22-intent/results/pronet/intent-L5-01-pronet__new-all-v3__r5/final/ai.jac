import from jaclang.byllm.lib { Model }
import from network { Person, Job, Connected, Posted, get_person, get_job }

obj FitRating {
    has score: int,
        reasoning: str;
}
sem FitRating.score = "Fit score from 0 (poor fit) to 100 (excellent fit).";
sem FitRating.reasoning = "Two to three sentences explaining the score, referencing the person's specific skills and current role against the job's needs.";

glob llm = Model(model_name="gpt-4o-mini");

def rate_person_job(person: Person, job: Job) -> FitRating by llm();
sem rate_person_job = "Rate how well this person fits this job opening, based on their headline, skills, and current role, versus the job's title, description, and required skills.";

def:protect rate_fit(person_id: str, job_id: str) -> FitRating | None {
    person = get_person(person_id);
    job = get_job(job_id);
    if person is None or job is None { return None; }
    return rate_person_job(person, job);
}

def list_people_tool -> list[str] {
    lines: list[str] = [];
    for p in [root -->][?:Person] {
        skills_text = ", ".join(p.skills) if p.skills else "none listed";
        work_text = f"works as {p.title} at {p.company}" if p.company else "no workplace recorded";
        lines.append(f"{p.name}: headline '{p.headline}'; skills: {skills_text}; {work_text}");
    }
    return lines;
}
sem list_people_tool = "List every person in the user's network, with their headline, skills, and workplace.";

def connections_tool(person_name: str) -> str {
    for p in [root -->][?:Person] {
        if p.name.lower() == person_name.strip().lower() {
            names = [c.name for c in [p ->:Connected:->]];
            if names { return f"{p.name} is connected to: {', '.join(names)}."; }
            return f"{p.name} has no connections yet.";
        }
    }
    return f"No person named '{person_name}' was found.";
}
sem connections_tool = "Look up who a specific person (by name) is connected to.";

def posts_tool(person_name: str) -> str {
    for p in [root -->][?:Person] {
        if p.name.lower() == person_name.strip().lower() {
            texts = [post.text for post in [p ->:Posted:->]];
            if texts { return f"Posts by {p.name}: {'; '.join(texts)}"; }
            return f"{p.name} has not posted anything yet.";
        }
    }
    return f"No person named '{person_name}' was found.";
}
sem posts_tool = "Look up the posts written by a specific person, by name.";

def list_jobs_tool -> list[str] {
    lines: list[str] = [];
    for j in [root -->][?:Job] {
        skills_text = ", ".join(j.skills) if j.skills else "none listed";
        lines.append(f"{j.title} at {j.company}: {j.description} (skills needed: {skills_text})");
    }
    return lines;
}
sem list_jobs_tool = "List every job opening saved by the user, with its description and required skills.";

def ask_network(question: str) -> str by llm(tools=[list_people_tool, connections_tool, posts_tool, list_jobs_tool]);
sem ask_network = "Answer the user's question about their professional network. Use the tools to look up real data before answering; never invent people, connections, posts or jobs. Be concise.";

def:protect ask_about_network(question: str) -> str {
    q = question.strip();
    if not q { return ""; }
    return ask_network(q);
}
