node Summary {
    has text: str,
        title: str,
        key_points: list[str],
        sentiment: str;
}

def simple_summarize(text: str) -> dict[str, any] {
    if not text.strip() {
        return {"success": False, "error": "Empty text"};
    }

    sentences = text.split(". ");
    words = text.lower().split();

    title_part = sentences[0] if len(sentences) > 0 else text;
    if len(title_part) > 60 {
        title_part = title_part[:60] + "...";
    }

    word_freq = {};
    stop_words = ["the", "a", "an", "and", "or", "but", "in", "on", "at", "to", "for", "of", "with", "by", "from", "is", "was", "are", "be", "been", "being", "have", "has", "had", "do", "does", "did", "will", "would", "could", "should", "may", "might", "must", "can", "this", "that", "these", "those", "i", "you", "he", "she", "it", "we", "they"];

    for w in words {
        w_lower = w.lower();
        if len(w_lower) > 3 and w_lower not in stop_words {
            if w_lower not in word_freq {
                word_freq[w_lower] = 0;
            }
            word_freq[w_lower] = word_freq[w_lower] + 1;
        }
    }

    key_words = sorted(word_freq.items(), key=lambda (item) { return -item[1]; })[:5];
    key_points = ["First point: " + sentences[0][:50] if len(sentences) > 0 else "Main content"];
    if len(sentences) > 1 {
        key_points.append("Second point: " + sentences[1][:50]);
    }
    if len(sentences) > 2 {
        key_points.append("Additional: " + sentences[2][:50]);
    }

    positive_words = ["good", "great", "excellent", "amazing", "wonderful", "perfect", "happy", "love", "best", "positive", "success", "achieved", "improved"];
    negative_words = ["bad", "terrible", "awful", "horrible", "worst", "sad", "hate", "failed", "poor", "negative", "problem", "issue", "error"];

    pos_count = 0;
    neg_count = 0;
    for w in words {
        w_lower = w.lower();
        if w_lower in positive_words {
            pos_count = pos_count + 1;
        }
        if w_lower in negative_words {
            neg_count = neg_count + 1;
        }
    }

    sentiment = "neutral";
    if pos_count > neg_count {
        sentiment = "positive";
    } elif neg_count > pos_count {
        sentiment = "negative";
    }

    return {
        "success": True,
        "title": title_part,
        "key_points": key_points,
        "sentiment": sentiment
    };
}

def:pub summarize(text: str) -> dict[str, any] {
    if not text.strip() {
        return {"success": False, "error": "Empty text"};
    }

    return simple_summarize(text);
}

def:protect add_summary(text: str, title: str, key_points: list[str], sentiment: str) -> Summary {
    return root ++> Summary(text=text, title=title, key_points=key_points, sentiment=sentiment);
}

def:protect list_summaries -> list[Summary] {
    return [root -->][?:Summary];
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
