enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
    has timestamp: int;
}

def:pub add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }

    subject: str = "Great feedback";
    points: list[str] = ["Point 1", "Point 2"];
    sentiment: Sentiment = Sentiment.POSITIVE;

    return root ++> Feedback(
        text=text.strip(),
        subject=subject,
        points=points,
        sentiment=sentiment,
        timestamp=0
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

walker:pub AllFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}
