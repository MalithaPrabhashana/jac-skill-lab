enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

node Summary {
    has text: str,
        title: str,
        points: list[str],
        sentiment: Sentiment,
        created: int;
}
