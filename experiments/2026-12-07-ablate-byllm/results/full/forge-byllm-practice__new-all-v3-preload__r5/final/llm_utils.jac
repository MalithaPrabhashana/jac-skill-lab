import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj SummaryResult {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

glob llm = Model(model_name="gpt-4o-mini");

def summarize_text(text: str) -> SummaryResult by llm();
sem summarize_text = "Summarize the given text. Extract a concise title, 3-5 key points, and determine overall sentiment.";
sem summarize_text.text = "The text to summarize.";
sem SummaryResult.title = "A short, descriptive title for the text (max 10 words).";
sem SummaryResult.key_points = "List of 3-5 key points from the text.";
sem SummaryResult.sentiment = "Overall sentiment: POSITIVE, NEGATIVE, or NEUTRAL.";
