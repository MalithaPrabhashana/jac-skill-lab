import from ai { analyze, FeedbackAnalysis, Sentiment }

node Feedback {
    has text: str,
        subject: str,
        points: list[str],
        sentiment: Sentiment;
}

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: FeedbackAnalysis | None = None;
    analysis = await analyze(text);
    if analysis is None { return None; }
    return root ++> Feedback(
        text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment
    );
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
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
