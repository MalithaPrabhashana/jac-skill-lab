import from jaclang.byllm.llm { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

sem FeedbackAnalysis.subject = "Short subject line (5-10 words) capturing the main topic.";
sem FeedbackAnalysis.points = "List of 3-5 key points or issues mentioned.";
sem FeedbackAnalysis.sentiment = "Overall sentiment: POSITIVE if praising, NEGATIVE if complaining, NEUTRAL if neither.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback for a bakery supply shop. Extract: (1) a subject line of 5-10 words, (2) 3-5 main points, (3) overall sentiment.";
sem analyze_feedback.text = "The customer feedback text.";
