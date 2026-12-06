import from jaclang.byllm.lib { Model }
import from models { FeedbackAnalysis }

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback. Return a brief subject line, the main points as a list, and overall sentiment.";
sem analyze_feedback.text = "The customer feedback text to analyze.";
