import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj Summary_obj {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Summary {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
    has original_text: str;
    has created_at: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def summarize_text(text: str) -> Summary_obj by llm();
sem summarize_text = "Analyze the given text and return a structured summary.";
sem summarize_text.text = "The text to summarize. Extract: title (short, under 10 words), key_points (3-5 main points as a list), and sentiment (POSITIVE, NEGATIVE, or NEUTRAL).";

async def:protect add_summary(text: str) -> Summary | None {
    summary_data: Summary_obj | None = None;
    summary_data = await summarize_text(text);
    if summary_data is None {
        return None;
    }
    return root ++> Summary(
        title=summary_data.title,
        key_points=summary_data.key_points,
        sentiment=summary_data.sentiment,
        original_text=text,
        created_at=0
    );
}

walker:protect ListSummaries {
    has reports: list[Summary] = [];
    can start with Root entry { visit [-->][?:Summary]; }
    can each with Summary entry { report here; }
}
