import from jaclang.byllm.lib { Model }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> FeedbackAnalysis by llm();
sem analyze = "Analyze customer feedback and extract subject, main points, and sentiment.";
sem analyze.text = "The customer feedback text to analyze.";
