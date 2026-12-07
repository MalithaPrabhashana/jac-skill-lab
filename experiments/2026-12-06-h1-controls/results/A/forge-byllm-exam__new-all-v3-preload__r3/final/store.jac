import from jaclang.byllm.lib { Model }
import time;

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: str;
    has created_at: float = 0.0;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze(text: str) -> FeedbackAnalysis by llm();
sem analyze = "Analyze customer feedback. Return a brief one-line subject, main points as a list, and sentiment (POSITIVE, NEGATIVE, or NEUTRAL).";
sem analyze.text = "The customer feedback text.";

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis = await analyze(text);
    return root ++> Feedback(
        text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=str(analysis.sentiment),
        created_at=time.time()
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}
