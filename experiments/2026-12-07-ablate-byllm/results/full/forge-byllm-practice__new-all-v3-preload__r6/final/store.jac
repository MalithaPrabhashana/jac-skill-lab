obj Summary {
    has title: str;
    has key_points: list[str];
    has sentiment: str;
}

node SummaryNode {
    has title: str;
    has key_points: list[str];
    has sentiment: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze_text(text: str) -> Summary by llm();
sem analyze_text = "Analyze the given text and provide a brief summary with key points and overall sentiment. Return in the specified format.";
sem analyze_text.text = "The text to analyze";
sem Summary.title = "A concise, informative title for the text in 5-10 words.";
sem Summary.key_points = "A list of 3-5 key points extracted from the text.";
sem Summary.sentiment = "The overall sentiment: 'positive', 'negative', or 'neutral'.";

async def:protect add_summary(text: str) -> SummaryNode | None {
    if not text.strip() { return None; }
    summary = await analyze_text(text);
    if summary is None { return None; }
    return root ++> SummaryNode(
        title=summary.title,
        key_points=summary.key_points,
        sentiment=summary.sentiment
    );
}

def:protect list_summaries -> list[SummaryNode] {
    return [root -->][?:SummaryNode];
}

def:protect remove_summary(summary_id: str) -> bool {
    for s in [root -->][?:SummaryNode] {
        if jid(s) == summary_id {
            del s;
            return True;
        }
    }
    return False;
}
