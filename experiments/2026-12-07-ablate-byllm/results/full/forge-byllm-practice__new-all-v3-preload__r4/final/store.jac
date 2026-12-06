import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj SummaryResult {
    has title: str;
    has keyPoints: list[str];
    has sentiment: Sentiment;
}

node Summary {
    has title: str;
    has keyPoints: list[str];
    has sentiment: Sentiment;
    has originalText: str;
    has createdAt: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def summarize_text(text: str) -> SummaryResult by llm();
sem summarize_text = "Analyze a text and generate a summary with key points and sentiment.";
sem summarize_text.text = "The text to analyze. Extract 2-3 key points, generate a concise title (5-10 words), and determine overall sentiment.";

async def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }

    result: SummaryResult | None = None;
    result = await summarize_text(text.strip());

    if result is None {
        return None;
    }

    import from datetime { datetime }
    now: int = int(datetime.now().timestamp() * 1000);

    return root ++> Summary(
        title=result.title,
        keyPoints=result.keyPoints,
        sentiment=result.sentiment,
        originalText=text.strip(),
        createdAt=now
    );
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
