import from jaclang.byllm.lib { Model }
import from types { Sentiment, Feedback }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

glob llm = Model(model_name="gpt-4o-mini");

def:priv analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback. Return a brief subject line (under 10 words), list of 2-4 main points, and sentiment (POSITIVE, NEGATIVE, or NEUTRAL).";
sem analyze_feedback.text = "The customer feedback text to analyze.";

async def:pub add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis = await analyze_feedback(text.strip());
    return root ++> Feedback(
        text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment,
        created_at=0
    );
}

def:pub list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}

def:pub remove_feedback(feedback_id: str) -> bool {
    for f in [root -->][?:Feedback] {
        if jid(f) == feedback_id {
            del f;
            return True;
        }
    }
    return False;
}
