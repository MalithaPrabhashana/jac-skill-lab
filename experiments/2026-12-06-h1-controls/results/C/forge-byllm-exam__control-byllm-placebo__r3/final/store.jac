import from analysis { Sentiment, FeedbackAnalysis, analyze_feedback }

node Feedback {
    has original_text: str;
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: FeedbackAnalysis | None = None;
    analysis = analyze_feedback(text);
    if analysis is None { return None; }

    feedback = root ++> Feedback(
        original_text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment
    );
    return feedback;
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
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
