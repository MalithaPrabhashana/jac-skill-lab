import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj SummaryData {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Summary {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
    has created_at: int;
}

def summarize_text(text: str) -> SummaryData by llm_model();
sem summarize_text = "Analyze the given text and provide a concise summary with a title, up to 5 key points, and overall sentiment.";
sem summarize_text.text = "The text to summarize";

glob llm_model = Model(model_name="zai-org/GLM-5.3-Flash");

async def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }
    data: SummaryData | None = None;
    data = await summarize_text(text);
    if data is None { return None; }
    summary = root ++> Summary(
        title=data.title,
        key_points=data.key_points,
        sentiment=data.sentiment,
        created_at=0
    );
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
