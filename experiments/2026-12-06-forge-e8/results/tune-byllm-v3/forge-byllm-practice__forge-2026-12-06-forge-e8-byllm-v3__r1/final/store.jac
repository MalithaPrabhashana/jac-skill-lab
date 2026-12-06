import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

node Entry {
    has title: str;
    has bullets: list[str];
    has tone: str;
    has original_text: str;
    has created_at: int;
}

sem Tone.POSITIVE = "A good or uplifting feeling, expressing satisfaction or optimism.";
sem Tone.NEGATIVE = "A bad, frustrated, or disappointed feeling, even if not explicitly negative words.";
sem Tone.NEUTRAL = "Purely factual and objective, with no clear positive or negative emotion.";

glob llm = Model(model_name="gpt-4o-mini");

def summarize(text: str) -> Brief by llm(temperature=0.2);
sem summarize = "Analyze text and produce a brief summary with title, key points, and overall tone.";
sem summarize.text = "The text to summarize and analyze for tone.";

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    result: Brief = summarize(text.strip());
    import datetime;
    ts = int(datetime.datetime.now().timestamp());
    return root ++> Entry(
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        original_text=text.strip(),
        created_at=ts
    );
}

def:protect list_entries -> list[Entry] {
    return [root -->][?:Entry];
}

def:protect get_entry(entry_id: str) -> Entry | None {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            return e;
        }
    }
    return None;
}

def:protect delete_entry(entry_id: str) -> bool {
    for e in [root -->][?:Entry] {
        if jid(e) == entry_id {
            del e;
            return True;
        }
    }
    return False;
}
