import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

glob llm = Model(model_name="gpt-4o-mini");

def:priv analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback and extract a subject line, main points, and overall sentiment.";
sem analyze_feedback.text = "The full customer feedback text to analyze.";
