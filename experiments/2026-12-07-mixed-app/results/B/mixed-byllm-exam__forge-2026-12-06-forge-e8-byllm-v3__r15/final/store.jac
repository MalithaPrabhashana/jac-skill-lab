import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

sem Brief.title = "A short, specific title naming the actual topic, five words or fewer.";
sem Brief.bullets = "Three key points, each a specific detail from the text, not a generic summary.";
sem Tone.POSITIVE = "The customer sounds happy, satisfied, or appreciative.";
sem Tone.NEGATIVE = "The customer sounds frustrated, angry, or disappointed.";
sem Tone.NEUTRAL = "The customer is factual or matter-of-fact, with no clear positive or negative feeling.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_message(text: str) -> Brief by llm(temperature=0.3);
sem analyze_message = "Analyze a customer message: produce a short title, three key points, and the customer's tone.";
sem analyze_message.text = "The customer message to analyze.";

node Message {
    has text: str;
    has title: str;
    has bullets: list[str];
    has tone: str;
    has shared_by: str | None = None;
}

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    result: Brief = analyze_message(text.strip());
    return root ++> Message(
        text=text.strip(),
        title=result.title,
        bullets=result.bullets,
        tone=result.tone.name.lower()
    );
}

walker:protect ListMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}
