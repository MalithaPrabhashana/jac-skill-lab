import from jaclang.byllm.lib { Model }
import from store { MessageAnalysis }

def:pub analyze_message(text: str) -> MessageAnalysis by llm();
sem analyze_message = "Analyze a customer message. Extract a short title (1 sentence, under 15 words), 2-3 key points, and sentiment. Return with sentiment as one of: positive (if customer is satisfied/happy), negative (if frustrated/upset), or neutral.";
sem analyze_message.text = "The customer message to analyze.";

glob llm = Model(model_name="gpt-4o-mini");
