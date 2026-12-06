import from llm_utils { summarize_text, SummaryResult, Sentiment }

node Summary {
    has original_text: str;
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

async def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }
    res: SummaryResult | None = None;
    res = await summarize_text(text);
    if res is None { return None; }
    return root ++> Summary(
        original_text=text.strip(),
        title=res.title,
        key_points=res.key_points,
        sentiment=res.sentiment
    );
}

async def:protect list_summaries -> list[Summary] {
    return [root -->][?:Summary];
}

async def:protect remove_summary(summary_id: str) -> bool {
    for s in [root -->][?:Summary] {
        if jid(s) == summary_id {
            del s;
            return True;
        }
    }
    return False;
}
