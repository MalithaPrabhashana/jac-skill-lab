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

glob recent_summaries: list[SummaryCard] = [];

def find_summary(summary_id: str) -> Summary | None {
    for s in [root -->][?:Summary] {
        if jid(s) == summary_id {
            return s;
        }
    }
    return None;
}

def:protect add_summary(text: str) -> SummaryCard | None {
    clean = text.strip();
    if clean == "" {
        return None;
    }
    b = brief(clean);
    made = root ++> Summary(title=b.title, source=clean, bullets=b.bullets, tone=b.tone.name.lower());
    card = SummaryCard(id=jid(made), title=made.title, tone=made.tone);
    recent_summaries.append(card);
    return card;
}

def:protect list_summaries -> list[SummaryCard] {
    return recent_summaries;
}

def:protect get_summary(summary_id: str) -> SummaryView | None {
    s = find_summary(summary_id);
    if s is None {
        return None;
    }
    return SummaryView(id=summary_id, title=s.title, source=s.source, bullets=s.bullets, tone=s.tone);
}
