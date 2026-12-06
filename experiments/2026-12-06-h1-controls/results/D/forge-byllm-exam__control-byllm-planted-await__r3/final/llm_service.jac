import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj Analysis {
    has subject: str,
        points: list[str],
        sentiment: Sentiment;
}

sem Analysis.subject = "A concise subject line, under 10 words, capturing the main topic or issue.";
sem Analysis.points = "Main points raised, as a list of 3-5 specific details from the feedback, not generic summaries.";
sem Analysis.sentiment = "Sentiment: POSITIVE if the feedback is happy or satisfied, NEGATIVE if frustrated or critical, NEUTRAL if factual or mixed.";

glob llm = Model(model_name="gpt-4o-mini");

def:pub analyze_feedback(text: str) -> Analysis by llm(temperature=0.2);
sem analyze_feedback = "Analyze customer feedback: extract a subject line, main points, and overall sentiment.";
sem analyze_feedback.text = "The customer feedback text to analyze.";
