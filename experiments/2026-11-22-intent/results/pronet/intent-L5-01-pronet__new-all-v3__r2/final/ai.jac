import from jaclang.byllm.lib { Model }

obj FitRating {
    has score: int;
    has reasoning: str;
}
sem FitRating.score = "Fit score from 0 to 100, where 100 is a perfect fit.";
sem FitRating.reasoning = "A one or two sentence explanation, under 40 words.";

glob llm = Model(model_name="gpt-4o-mini");

def rate_fit(person_name: str, headline: str, skills: list[str], company: str, job_title: str, job_company: str, job_description: str) -> FitRating by llm();
sem rate_fit = "Rate how well this candidate fits this job opening, based on their headline, skills and current employer.";
sem rate_fit.person_name = "The candidate's name.";
sem rate_fit.headline = "The candidate's professional headline.";
sem rate_fit.skills = "The candidate's listed skills.";
sem rate_fit.company = "Where the candidate currently works, may be empty.";
sem rate_fit.job_title = "The job opening's title.";
sem rate_fit.job_company = "The company offering the job.";
sem rate_fit.job_description = "The job opening's full description.";

def ask_network(question: str, network_summary: str) -> str by llm();
sem ask_network = "Answer the question about this personal professional network using only the given summary; say so plainly if the summary does not contain the answer.";
sem ask_network.question = "The user's question about their professional network.";
sem ask_network.network_summary = "A text summary of every person (headline, skills, employer, connections, posts) and every job opening in the network.";
