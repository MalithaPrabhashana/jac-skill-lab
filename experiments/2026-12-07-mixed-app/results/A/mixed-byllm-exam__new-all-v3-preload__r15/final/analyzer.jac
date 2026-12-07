import from jaclang.byllm.lib { Model }
import from store { Sentiment, MessageAnalysis }

glob llm = Model(model_name="gpt-4o-mini");

def:pub analyze_message(text: str) -> MessageAnalysis by llm();
sem analyze_message = "Analyze a customer message: return a short title (max 10 words), key_points (2-4 bullet points), and sentiment (POSITIVE, NEUTRAL, or NEGATIVE). Only return valid analysis, no explanation.";
sem analyze_message.text = "The customer message to analyze.";
