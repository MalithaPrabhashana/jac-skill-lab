import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

obj FitRating {
    has score: int;
    has rationale: str;
}

def rate_fit(
    person_name: str,
    headline: str,
    skills: list[str],
    company: str,
    title: str,
    job_title: str,
    job_company: str,
    job_description: str
) -> FitRating by llm();
sem rate_fit = "Rate how well this person fits the job opening. score is an integer from 0 to 100. rationale is one or two sentences explaining the score.";
sem rate_fit.person_name = "The person's name.";
sem rate_fit.headline = "The person's professional headline.";
sem rate_fit.skills = "The person's listed skills.";
sem rate_fit.company = "Where the person currently works.";
sem rate_fit.title = "The person's current job title.";
sem rate_fit.job_title = "The title of the job opening.";
sem rate_fit.job_company = "The company offering the job.";
sem rate_fit.job_description = "The description and requirements of the job opening.";

def ask_network(question: str, context: str) -> str by llm();
sem ask_network = "Answer the question about the user's professional network using only the given context. If the answer cannot be found in the context, say so plainly.";
sem ask_network.question = "The user's question about their network.";
sem ask_network.context = "A text summary of the people, their skills, connections, and posts in the network.";
