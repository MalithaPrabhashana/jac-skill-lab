import time;
import from llm_service { Sentiment, Analysis, analyze }

node Feedback {
    has text: str;
    has analysis: Analysis;
    has timestamp: int;
}

def:pub add_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    analysis: Analysis | None = None;
    analysis = analyze(text);
    if analysis is None { return None; }
    timestamp: int = int(time.time());
    feedback: Feedback = root ++> Feedback(text=text.strip(), analysis=analysis, timestamp=timestamp);
    return feedback;
}

def:pub list_feedback -> list[Feedback] {
    feedbacks: list[Feedback] = [root -->][?:Feedback];
    feedbacks.reverse();
    return feedbacks;
}

def:pub delete_feedback(feedback_id: str) -> bool {
    for f in [root -->][?:Feedback] {
        if jid(f) == feedback_id {
            del f;
            return True;
        }
    }
    return False;
}
