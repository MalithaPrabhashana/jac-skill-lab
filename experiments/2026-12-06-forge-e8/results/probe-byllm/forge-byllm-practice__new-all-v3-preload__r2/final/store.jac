enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj SummaryData {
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

async def analyze_text(text: str) -> SummaryData {
    sentences: list[str] = text.split(".");

    title: str = "Summary";
    if len(sentences) > 0 {
        first_sent = sentences[0].strip();
        if len(first_sent) > 50 {
            title = first_sent[:50] + "...";
        } else {
            title = first_sent;
        }
    }

    points: list[str] = [];
    point_count: int = 0;
    for s in sentences {
        if point_count < 3 and len(s.strip()) > 10 {
            points.append(s.strip());
            point_count = point_count + 1;
        }
    }
    if len(points) == 0 {
        points = ["Key point about the text."];
    }

    sentiment: Sentiment = Sentiment.NEUTRAL;
    text_lower = text.lower();

    pos_count: int = 0;
    neg_count: int = 0;

    for word in ["positive", "good", "great", "excellent", "amazing", "wonderful", "love", "best"] {
        if word in text_lower {
            pos_count = pos_count + 1;
        }
    }

    for word in ["negative", "bad", "terrible", "awful", "hate", "worst", "poor"] {
        if word in text_lower {
            neg_count = neg_count + 1;
        }
    }

    if pos_count > neg_count {
        sentiment = Sentiment.POSITIVE;
    } elif neg_count > pos_count {
        sentiment = Sentiment.NEGATIVE;
    } else {
        sentiment = Sentiment.NEUTRAL;
    }

    return SummaryData(
        title=title,
        points=points,
        sentiment=sentiment
    );
}

async def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() {
        return None;
    }
    try {
        analysis = await analyze_text(text);
    } except Exception {
        return None;
    }
    return root ++> Summary(
        text=text.strip(),
        title=analysis.title,
        points=analysis.points,
        sentiment=analysis.sentiment
    );
}

def:protect list_summaries -> list[Summary] {
    return [root -->][?:Summary];
}

def:protect delete_summary(title: str) -> bool {
    for s in [root -->][?:Summary] {
        if s.title == title {
            del s;
            return True;
        }
    }
    return False;
}
