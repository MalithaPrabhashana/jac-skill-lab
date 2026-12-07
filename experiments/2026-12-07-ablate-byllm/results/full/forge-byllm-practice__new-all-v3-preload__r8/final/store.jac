enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj SummaryResult {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Summary {
    has text: str;
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
    has id: int = 0;
}

def analyze_sentiment(text: str) -> Sentiment {
    lower = text.lower();
    positive_words = ["great", "excellent", "amazing", "wonderful", "fantastic", "outstanding", "thrilled", "excited", "success", "breakthrough", "record", "surge", "growth", "innovation"];
    negative_words = ["terrible", "awful", "horrible", "bad", "failed", "failure", "decline", "loss", "risk", "concern", "warning", "dropped"];

    pos_count = sum([1 for word in positive_words if word in lower]);
    neg_count = sum([1 for word in negative_words if word in lower]);

    if pos_count > neg_count {
        return Sentiment.POSITIVE;
    } elif neg_count > pos_count {
        return Sentiment.NEGATIVE;
    } else {
        return Sentiment.NEUTRAL;
    }
}

def generate_summary(text: str) -> SummaryResult {
    sentences = [s.strip() for s in text.split(".") if s.strip()];
    first_sent = sentences[0] if len(sentences) > 0 else "Summary";
    title = (first_sent[:50] + "...") if len(first_sent) > 50 else first_sent;

    words = text.split();
    key_phrases = [];
    if len(words) > 10 { key_phrases.append(words[0] + " " + words[1]); }
    if len(words) > 20 { key_phrases.append(words[10] + " " + words[11]); }
    if len(words) > 30 { key_phrases.append(words[20] + " " + words[21]); }
    if len(key_phrases) == 0 { key_phrases.append(words[0] if len(words) > 0 else "Content"); }

    sentiment = analyze_sentiment(text);

    return SummaryResult(
        title=title,
        key_points=key_phrases,
        sentiment=sentiment
    );
}

async def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() {
        return None;
    }
    result = generate_summary(text);
    return root ++> Summary(
        text=text,
        title=result.title,
        key_points=result.key_points,
        sentiment=result.sentiment
    );
}

def:protect list_summaries -> list[Summary] {
    return [root -->][?:Summary];
}

def:protect delete_summary(summary_index: str) -> bool {
    summaries: list[Summary] = [root -->][?:Summary];
    idx: int = int(summary_index);
    if idx >= 0 and idx < len(summaries) {
        del summaries[idx];
        return True;
    }
    return False;
}
