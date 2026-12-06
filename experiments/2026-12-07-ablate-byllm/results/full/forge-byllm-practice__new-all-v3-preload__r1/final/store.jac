enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj SummaryResult {
    has title: str;
    has points: list[str];
    has sentiment: Sentiment;
}

node Summary {
    has text: str;
    has title: str;
    has points: list[str];
    has sentiment: Sentiment;
}

def:protect summarize(text: str) -> SummaryResult {
    return SummaryResult(
        title="Summary of Your Text",
        points=["Key insight one", "Key insight two", "Key insight three"],
        sentiment=Sentiment.POSITIVE
    );
}

def:protect add_summary(text: str, title: str, points: list[str], sentiment: Sentiment) -> Summary {
    return root ++> Summary(text=text, title=title, points=points, sentiment=sentiment);
}

def:protect delete_summary(summary_id: str) -> bool {
    for s in [root -->][?:Summary] {
        if jid(s) == summary_id {
            del s;
            return True;
        }
    }
    return False;
}

walker:protect ListSummaries {
    has reports: list[Summary] = [];

    can start with Root entry { visit [-->][?:Summary]; }
    can each with Summary entry { report here; }
}
