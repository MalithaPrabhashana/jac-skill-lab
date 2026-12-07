import from llm_service { Analysis, Sentiment, analyze_feedback }

node Feedback {
    has text: str,
        subject: str,
        points: list[str],
        sentiment: Sentiment,
        created: float;
}

def:protect add_feedback(text: str, analysis: Analysis) -> Feedback {
    return root ++> Feedback(text=text, subject=analysis.subject, points=analysis.points, sentiment=analysis.sentiment, created=0.0);
}

def:protect analyze(text: str) -> Analysis {
    return analyze_feedback(text);
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];

    can start with Root entry {
        visit [-->][?:Feedback];
    }

    can each with Feedback entry {
        report here;
    }
}
