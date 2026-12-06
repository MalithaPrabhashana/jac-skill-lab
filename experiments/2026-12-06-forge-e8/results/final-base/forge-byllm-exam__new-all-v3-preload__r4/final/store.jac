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
    has sentiment: Sentiment;
    has ts: int;
}

def analyze_feedback(text: str) -> FeedbackAnalysis {
    words = text.lower().split();

    positive_words = ["great", "excellent", "amazing", "love", "happy", "perfect", "good", "best", "wonderful"];
    negative_words = ["bad", "terrible", "awful", "hate", "poor", "worst", "broken", "issue", "problem", "disappointing"];

    pos_count = 0;
    neg_count = 0;

    for word in words {
        if word in positive_words { pos_count += 1; }
        if word in negative_words { neg_count += 1; }
    }

    sentiment = Sentiment.NEUTRAL;
    if pos_count > neg_count { sentiment = Sentiment.POSITIVE; }
    elif neg_count > pos_count { sentiment = Sentiment.NEGATIVE; }

    subject_words = text.split(".")[:1];
    subject = subject_words[0][:60] if len(subject_words) > 0 else "Feedback";
    if len(subject) > 60 { subject = subject[:57] + "..."; }

    points: list[str] = [];
    sentences = text.split(".");
    for sent in sentences {
        trimmed = sent.strip();
        if len(trimmed) > 10 and len(points) < 3 {
            if len(trimmed) > 80 {
                points.append(trimmed[:77] + "...");
            } else {
                points.append(trimmed);
            }
        }
    }

    if len(points) == 0 {
        points.append(text[:80] if len(text) > 80 else text);
    }

    return FeedbackAnalysis(subject=subject, points=points, sentiment=sentiment);
}

async def:protect add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis = analyze_feedback(text);
    if analysis is None {
        return None;
    }
    return root ++> Feedback(
        text=text.strip(),
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment,
        ts=int(time.time())
    );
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

walker:protect FeedbackStats {
    has positive: int = 0,
        negative: int = 0,
        neutral: int = 0;

    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry {
        if here.sentiment == Sentiment.POSITIVE { self.positive += 1; }
        elif here.sentiment == Sentiment.NEGATIVE { self.negative += 1; }
        else { self.neutral += 1; }
    }
}
