"""AI features: rating a person's fit for a job, and answering questions about the network."""

import from jaclang.byllm.lib { Model }
import from .network { Person, JobOpening, my_person, get_person, get_job, connections_of, posts_of }

glob llm = Model(model_name="gpt-4o-mini");

obj FitRating {
    has score: int;
    has rationale: str;
}
sem FitRating.score = "Fit score from 0 (poor fit) to 100 (excellent fit).";
sem FitRating.rationale = "One or two sentence explanation of the score, mentioning skill overlap.";

def rate_person_for_job(
    person_name: str, headline: str, company: str, skills: list[str],
    job_title: str, job_company: str, job_description: str, job_skills: list[str]
) -> FitRating by llm();
sem rate_person_for_job = "Rate how well this candidate's profile fits the job opening.";
sem rate_person_for_job.person_name = "The candidate's name.";
sem rate_person_for_job.headline = "The candidate's professional headline.";
sem rate_person_for_job.company = "Where the candidate currently works.";
sem rate_person_for_job.skills = "The candidate's listed skills.";
sem rate_person_for_job.job_title = "The job title being hired for.";
sem rate_person_for_job.job_company = "The company hiring for this role.";
sem rate_person_for_job.job_description = "The job description.";
sem rate_person_for_job.job_skills = "Skills required for the job.";

def answer_about_network(question: str, context: str) -> str by llm();
sem answer_about_network = "Answer the question about the user's professional network using only the given context. Be concise and specific.";
sem answer_about_network.question = "The user's question.";
sem answer_about_network.context = "Facts about the user's own profile, connections and their recent posts.";

def:protect rate_fit(person_id: str, job_id: str) -> FitRating | None {
    p = get_person(person_id);
    j = get_job(job_id);
    if p is None or j is None {
        return None;
    }
    return rate_person_for_job(
        p.name, p.headline, p.company, p.skills,
        j.title, j.company, j.description, j.skills
    );
}

def:protect ask_about_my_network(question: str) -> str {
    me = my_person();
    if me is None {
        return "Create your profile first so I know who you are.";
    }
    lines: list[str] = [];
    lines.append("My name: " + me.name);
    lines.append("My headline: " + me.headline);
    lines.append("My company: " + me.company);
    lines.append("My skills: " + ", ".join(me.skills));
    conns = connections_of(jid(me));
    lines.append("My connections (" + str(len(conns)) + "):");
    for c in conns {
        lines.append("- " + c.name + ", " + c.headline + ", works at " + c.company + ", skills: " + ", ".join(c.skills));
    }
    lines.append("Recent posts from my connections (newest first):");
    for c in conns {
        for post in posts_of(jid(c))[:5] {
            lines.append("- " + c.name + ": " + post.text);
        }
    }
    mine_posts = posts_of(jid(me));
    lines.append("My own recent posts:");
    for post in mine_posts[:10] {
        lines.append("- " + post.text);
    }
    context = "\n".join(lines);
    return answer_about_network(question, context);
}
