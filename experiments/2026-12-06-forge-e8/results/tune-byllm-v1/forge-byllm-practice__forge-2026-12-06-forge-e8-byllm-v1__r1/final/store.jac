import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A positive or happy feeling.";
sem Tone.NEGATIVE = "A negative or frustrated feeling.";
sem Tone.NEUTRAL = "Purely factual, with no clear positive or negative feeling.";

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";

node Summary {
    has title: str;
    has bullets: list[str];
    has tone: str;
    has original_text: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def brief(text: str) -> Brief by llm(temperature=0.2);
sem brief = "Read pasted text and produce a short brief of it.";
sem brief.text = "The text to summarize.";

def:protect add_summary(text: str) -> Summary | None {
    text = text.strip();
    if not text {
        return None;
    }
    result: Brief = brief(text);
    s = root ++> Summary(
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        original_text=text
    );
    return s;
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
