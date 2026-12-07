import summarize;

node Summary {
    has title: str,
        key_points: list[str],
        sentiment: str,
        created_at: int;
}

def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }

    result: dict[str, any] = summarize.summarize_text(text);

    key_points: list[str] = [];
    for point in result["key_points"] {
        key_points.append(str(point));
    }

    summary = Summary(
        title=str(result["title"]),
        key_points=key_points,
        sentiment=str(result["sentiment"]),
        created_at=0
    );
    root ++> summary;
    return summary;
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
