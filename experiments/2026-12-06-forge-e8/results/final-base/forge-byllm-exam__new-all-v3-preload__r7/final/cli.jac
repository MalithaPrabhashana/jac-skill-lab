import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback. Return a brief subject line (under 10 words), list of 2-4 main points, and sentiment (POSITIVE, NEGATIVE, or NEUTRAL).";
sem analyze_feedback.text = "The customer feedback text to analyze.";

with entry:__main__ {
    print("Customer Feedback Analyzer");
    print("==========================\n");
    print("This app analyzes customer feedback using LLM.\n");
    print("To use the app, run: jac run main.jac");
    print("Then visit: http://localhost:8000\n");
}
