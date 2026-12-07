import from models { Feedback, Sentiment, FeedbackAnalysis }
import from llm { analyze_feedback }

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }

    analysis: FeedbackAnalysis | None = None;
    analysis = analyze_feedback(text.strip());
    if analysis is None { return None; }

    import time;
    return root ++> Feedback(
        raw_text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment,
        timestamp=int(time.time())
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry {
        report here;
    }
}
