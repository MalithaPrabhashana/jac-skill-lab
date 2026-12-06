import from jaclang.byllm.lib { Model }

node Summary {
    has title: str,
        bullets: list[str],
        tone: str,
        created_at: int;
}

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";
sem Tone.POSITIVE = "Optimistic, satisfied, happy, or appreciative tone.";
sem Tone.NEGATIVE = "Frustrated, disappointed, angry, or critical tone.";
sem Tone.NEUTRAL = "Factual and objective with no clear emotional tone.";

glob llm = Model(model_name="gpt-4o-mini");

def brief(text: str) -> Brief by llm(temperature=0.2);
sem brief = "Analyze text and produce a brief summary with title, key points, and overall tone.";
sem brief.text = "The text to summarize.";

def:protect add_summary(text: str) -> Summary | None {
    if not text.strip() { return None; }
    result: Brief = brief(text.strip());
    return root ++> Summary(
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower(),
        created_at=0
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

walker:protect AllSummaries {
    has reports: list[Summary] = [];
    can start with Root entry { visit [-->][?:Summary]; }
    can each with Summary entry { report here; }
}
