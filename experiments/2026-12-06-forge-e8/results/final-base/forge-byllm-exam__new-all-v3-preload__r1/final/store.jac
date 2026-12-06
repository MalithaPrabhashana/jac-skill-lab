import from jaclang.byllm.lib { Model, OutputConversionError }
import from types { Feedback }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback and extract subject line, main points, and sentiment.";
sem analyze_feedback.text = "The customer feedback text to analyze.";
sem FeedbackAnalysis.subject = "A short subject line (5-10 words) summarizing the feedback.";
sem FeedbackAnalysis.points = "List of 2-4 main points raised by the customer.";
sem FeedbackAnalysis.sentiment = "Overall sentiment: POSITIVE if satisfied or complimentary, NEGATIVE if complaining or critical, NEUTRAL if informational.";

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: FeedbackAnalysis | None = None;
    analysis = await analyze_feedback(text);
    if analysis is None { return None; }
    sentiment_str: str = "";
    if analysis.sentiment == Sentiment.POSITIVE { sentiment_str = "POSITIVE"; }
    elif analysis.sentiment == Sentiment.NEGATIVE { sentiment_str = "NEGATIVE"; }
    else { sentiment_str = "NEUTRAL"; }
    feedback = Feedback(
        text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=sentiment_str
    );
    return root ++> feedback;
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}

def:protect remove_feedback(feedback_id: str) -> bool {
    for f in [root -->][?:Feedback] {
        if jid(f) == feedback_id {
            del f;
            return True;
        }
    }
    return False;
}
