import from llm_config { Sentiment, FeedbackAnalysis, analyze_feedback }

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }

    analysis: FeedbackAnalysis | None = None;
    analysis = await analyze_feedback(text.strip());

    if analysis is None { return None; }

    return root ++> Feedback(
        text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}

def:protect delete_feedback(feedback_id: str) -> bool {
    for f in [root -->][?:Feedback] {
        if jid(f) == feedback_id {
            del f;
            return True;
        }
    }
    return False;
}
