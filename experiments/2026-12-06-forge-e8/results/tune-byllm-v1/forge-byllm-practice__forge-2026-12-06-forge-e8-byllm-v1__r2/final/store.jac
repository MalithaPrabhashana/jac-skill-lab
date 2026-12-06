import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A good or satisfied feeling.";
sem Tone.NEGATIVE = "A bad or frustrated feeling.";
sem Tone.NEUTRAL = "Purely factual, with no clear positive or negative feeling.";

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";
sem Brief.tone = "The overall tone of the text.";

node Summary {
    has title: str;
    has bullets: list[str];
    has tone: str;
    has created_at: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def:pub generate_brief(text: str) -> Brief by llm(temperature=0.2);
sem generate_brief = "Read pasted text and produce a short brief of it.";
sem generate_brief.text = "The text to summarize.";

def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }
    brief: Brief = generate_brief(text.strip());
    import datetime;
    created_at = int(datetime.datetime.now().timestamp() * 1000);
    summary = root ++> Summary(
        title=brief.title,
        bullets=brief.bullets,
        tone=brief.tone.name.lower(),
        created_at=created_at
    );
    return summary;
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
