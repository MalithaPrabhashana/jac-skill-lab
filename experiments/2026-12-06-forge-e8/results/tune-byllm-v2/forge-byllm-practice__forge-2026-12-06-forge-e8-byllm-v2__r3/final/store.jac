import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A good, optimistic or pleased feeling.";
sem Tone.NEGATIVE = "A bad or frustrated feeling.";
sem Tone.NEUTRAL = "Purely factual, with no clear positive or negative feeling.";

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";

node Entry {
    has title: str;
    has bullets: list[str];
    has tone: str;
}

glob llm = Model(model_name="gpt-4o-mini");

def brief(text: str) -> Brief by llm(temperature=0.2);
sem brief = "Read text and produce a short brief of it.";
sem brief.text = "The text to summarize.";

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    result: Brief = brief(text.strip());
    return root ++> Entry(
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower()
    );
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
