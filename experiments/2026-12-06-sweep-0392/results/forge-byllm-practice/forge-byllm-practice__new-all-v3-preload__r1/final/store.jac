node SummaryRecord {
    has original_text: str;
    has title: str;
    has key_points: list[str];
    has sentiment: str;
}

def:pub add_summary(original_text: str, title: str, key_points: list[str], sentiment: str) -> SummaryRecord | None {
    if not original_text.strip() { return None; }
    return root ++> SummaryRecord(
        original_text=original_text,
        title=title,
        key_points=key_points,
        sentiment=sentiment
    );
}

def:pub list_summaries -> list[SummaryRecord] {
    return [root -->][?:SummaryRecord];
}

def:pub remove_summary(summary_id: str) -> bool {
    for s in [root -->][?:SummaryRecord] {
        if jid(s) == summary_id {
            del s;
            return True;
        }
    }
    return False;
}
