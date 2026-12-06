import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "Guest is happy, satisfied, or complimentary.";
sem Tone.NEGATIVE = "Guest is frustrated, angry, or complaining.";
sem Tone.NEUTRAL = "Guest is factual or neutral, without clear positive or negative emotion.";

obj Triage {
    has title: str;
    has points: list[str];
    has tone: Tone;
}
sem Triage.title = "A short, specific title naming what the message is about, five words or fewer.";
sem Triage.points = "Three to five key points from the message, each a specific detail not a generic summary.";
sem Triage.tone = "The guest's emotional tone based on the message.";

node Message {
    has original: str;
    has title: str;
    has points: list[str];
    has tone: str;
    has ts: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def triage(text: str) -> Triage by llm(temperature=0.3);
sem triage = "Read a guest message and triage it into title, key points, and tone.";
sem triage.text = "The guest's message text.";

def:protect add_message(text: str) -> Message | None {
    if not text.strip() { return None; }
    triaged: Triage = triage(text.strip());
    msg: Message = Message(
        original=text.strip(),
        title=triaged.title,
        points=triaged.points,
        tone=triaged.tone.name.lower(),
        ts=0
    );
    return root ++> msg;
}

walker:protect ListMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}
