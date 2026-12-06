import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "A good, satisfied, or optimistic feeling.";
sem Tone.NEGATIVE = "A bad, frustrated, or pessimistic feeling, even if the text uses no negative words.";
sem Tone.NEUTRAL = "Purely factual, with no clear positive or negative feeling.";

obj Brief { has title: str; has bullets: list[str]; has tone: Tone; }
sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";
sem Brief.tone = "The overall tone of the text.";

glob llm = Model(model_name="gpt-4o-mini");

def brief(text: str) -> Brief by llm(temperature=0.2);
sem brief = "Read the pasted text and produce a short brief of it with title, key points, and tone.";
sem brief.text = "The text to summarize.";

node Entry {
    has title: str,
        bullets: list[str],
        tone: str;
}

def:protect add_entry(text: str) -> Entry | None {
    if not text.strip() { return None; }
    result: Brief = brief(text.strip());
    `entry = Entry(title=result.title, bullets=result.bullets, tone=result.tone.name.lower());
    return root ++> `entry;
}

walker:protect ListEntries {
    has reports: list[Entry] = [];
    can start with Root entry { visit [-->][?:Entry]; }
    can each with Entry entry { report here; }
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
