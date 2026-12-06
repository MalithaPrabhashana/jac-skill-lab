import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A good, optimistic or pleased feeling.";
sem Tone.NEGATIVE = "A bad, frustrated, or concerned feeling.";
sem Tone.NEUTRAL = "Factual or informational, with no clear positive or negative emotion.";

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not generic summary.";
sem Brief.tone = "The overall emotional tone of the text.";

node Entry {
    has title: str,
        bullets: list[str],
        tone: str,
        created: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def brief(text: str) -> Brief by llm(temperature=0.2);
sem brief = "Analyze the pasted text and produce a brief summary.";
sem brief.text = "The text to summarize.";

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    result: Brief = brief(text.strip());
    import datetime;
    created: int = int(datetime.datetime.now().timestamp());
    return root ++> Entry(title=result.title, bullets=result.bullets, tone=result.tone.name.lower(), created=created);
}

def:protect list_entries -> list[Entry] {
    return [root -->][?:Entry];
}

def:protect remove_entry(entry_id: str) -> bool {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            del e;
            return True;
        }
    }
    return False;
}
