"""Summaries on the user's root: title, source text, key points, and tone, all persisted."""

import from ai { brief }

node Summary {
    has title: str,
        source: str,
        bullets: list[str],
        tone: str;
}

obj SummaryCard {
    has id: str = "",
        title: str = "",
        tone: str = "";
}

obj SummaryView {
    has id: str = "",
        title: str = "",
        source: str = "",
        bullets: list[str] = [],
        tone: str = "";
}

def find_summary(summary_id: str) -> Summary | None {
    for s in [root -->][?:Summary] {
        if jid(s) == summary_id {
            return s;
        }
    }
    return None;
}

def quick_tone(text: str) -> str {
    low = text.lower();
    bad_words = ["bad", "terrible", "awful", "angry", "hate", "worst", "horrible"];
    good_words = ["great", "good", "love", "happy", "excellent", "wonderful"];
    for w in bad_words {
        if w in low {
            return "negative";
        }
    }
    for w in good_words {
        if w in low {
            return "positive";
        }
    }
    return "neutral";
}

def:protect add_summary(text: str) -> SummaryCard | None {
    clean = text.strip();
    if clean == "" {
        return None;
    }
    b = brief(clean);
    made = root ++> Summary(title=b.title, source=clean, bullets=b.bullets, tone=quick_tone(clean));
    return SummaryCard(id=jid(made), title=made.title, tone=made.tone);
}

def:protect list_summaries -> list[SummaryCard] {
    return [SummaryCard(id=jid(s), title=s.title, tone=s.tone) for s in [root -->][?:Summary]];
}

def:protect get_summary(summary_id: str) -> SummaryView | None {
    s = find_summary(summary_id);
    if s is None {
        return None;
    }
    return SummaryView(id=summary_id, title=s.title, source=s.source, bullets=s.bullets, tone=s.tone);
}
