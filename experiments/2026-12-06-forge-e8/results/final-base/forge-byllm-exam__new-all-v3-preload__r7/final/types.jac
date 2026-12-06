enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

node Feedback {
    has text: str,
        subject: str,
        points: list[str],
        sentiment: Sentiment,
        created_at: int;
}
