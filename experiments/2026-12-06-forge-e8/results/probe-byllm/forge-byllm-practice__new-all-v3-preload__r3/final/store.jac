import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj Summary {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Summarized {
    has title: str;
    has key_points: list[str];
    has sentiment: str;
    has original_text: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def summarize(text: str) -> Summary by llm();
sem summarize = "Summarize the given text. Return a title (under 10 words), 3-5 key points, and overall sentiment (POSITIVE, NEGATIVE, or NEUTRAL).";
sem summarize.text = "The text to summarize.";

async def:pub add_summary(text: str) -> Summarized {
    result: Summary = await summarize(text.strip());
    return root ++> Summarized(
        title=result.title,
        key_points=result.key_points,
        sentiment=result.sentiment.name,
        original_text=text.strip()
    );
}

def:pub list_summaries -> list[Summarized] {
    return [root -->][?:Summarized];
}

def:pub remove_summary(summary_id: str) -> bool {
    for s in [root -->][?:Summarized] {
        if jid(s) == summary_id {
            del s;
            return True;
        }
    }
    return False;
}
