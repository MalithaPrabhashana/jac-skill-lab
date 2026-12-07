enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has text: str;
    has title: str = "";
    has key_points: list[str] = [];
    has sentiment: Sentiment = Sentiment.NEUTRAL;
    has created_by: str = "";
    has assigned_to: str | None = None;
}
