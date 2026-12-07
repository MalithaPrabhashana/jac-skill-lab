import from jaclang.byllm.lib { Model }
import from models { Summary, Sentiment }

obj SummaryResult {
    has title: str,
        points: list[str],
        sentiment: Sentiment;
}

sem SummaryResult.title = "A short, concise title (under 10 words).";
sem SummaryResult.points = "2-4 key points as a list of strings.";
sem SummaryResult.sentiment = "Overall sentiment of the text: POSITIVE, NEGATIVE, or NEUTRAL.";

glob llm = Model(model_name="gpt-4o-mini");

def summarize(text: str) -> SummaryResult by llm();
sem summarize = "Analyze and summarize the given text.";
sem summarize.text = "The text to summarize and analyze.";

async def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }

    result: SummaryResult | None = None;
    result = await summarize(text.strip());
    if result is None { return None; }

    return root ++> Summary(
        text=text.strip(),
        title=result.title,
        points=result.points,
        sentiment=result.sentiment,
        created=0
    );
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
