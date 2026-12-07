enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj SummaryData {
    has title: str,
        key_points: list[str],
        sentiment: Sentiment;
}

node Summary {
    has text: str,
        title: str,
        key_points: list[str],
        sentiment: Sentiment;
}

def:protect generate_summary(text: str) -> SummaryData {
    # Mock implementation - returns a simple summary
    # First 60 chars or first sentence as title
    title: str = "";
    if len(text) > 60 {
        title = text[0:60] + "...";
    } else {
        title = text;
    }

    # Determine sentiment from keywords
    text_lower = text.lower();
    has_positive = ("great" in text_lower) or ("good" in text_lower) or ("excellent" in text_lower) or ("love" in text_lower);
    has_negative = ("bad" in text_lower) or ("terrible" in text_lower) or ("hate" in text_lower) or ("awful" in text_lower);

    sentiment: Sentiment = Sentiment.NEUTRAL;
    if has_positive and not has_negative {
        sentiment = Sentiment.POSITIVE;
    } elif has_negative and not has_positive {
        sentiment = Sentiment.NEGATIVE;
    }

    # Generate simple key points
    key_points: list[str] = [
        "Main topic discussed in the text",
        "Important details and information",
        "Summary of key takeaways"
    ];

    return SummaryData(title=title, key_points=key_points, sentiment=sentiment);
}

def:protect add_summary_node(text: str, title: str, key_points: list[str], sentiment: Sentiment) -> Summary {
    return root ++> Summary(text=text, title=title, key_points=key_points, sentiment=sentiment);
}

def:protect list_summaries -> list[Summary] {
    return [root -->][?:Summary];
}

def:protect remove_summary(summary_id: str) -> bool {
    for s in [root -->][?:Summary] {
        if jid(s) == summary_id {
            del s;
            return True;
        }
    }
    return False;
}
