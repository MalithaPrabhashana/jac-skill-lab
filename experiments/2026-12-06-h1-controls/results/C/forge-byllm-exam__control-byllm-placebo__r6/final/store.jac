import from jaclang.byllm.lib { OutputConversionError, Model }

node Feedback {
    has text: str,
        subject: str,
        points: list[str],
        sentiment: str,
        timestamp: int;
}

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
obj Analysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

glob llm = Model(model_name="gpt-4o-mini");

def:protect analyze_feedback(text: str) -> Analysis by llm();
sem analyze_feedback = "Analyze customer feedback for a bakery supply shop. Extract the subject line (one short sentence), identify 2-3 main points they raised, and determine overall sentiment."
sem analyze_feedback.text = "The customer's feedback message."

def:protect add_feedback(text: str, analysis: Analysis) -> Feedback {
    import datetime;
    timestamp: int = int(datetime.datetime.now().timestamp());
    f = Feedback(
        text=text,
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment.name,
        timestamp=timestamp
    );
    return root ++> f;
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}

def:protect get_all_feedback -> list[Feedback] {
    res = root spawn ListFeedback();
    return sorted(res.reports, key=lambda (f: Feedback) -> int { return -f.timestamp; });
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
