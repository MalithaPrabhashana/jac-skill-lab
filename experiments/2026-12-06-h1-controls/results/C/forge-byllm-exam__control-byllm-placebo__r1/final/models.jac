enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

node Feedback {
    has raw_text: str;
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
    has timestamp: int;
}
