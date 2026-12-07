import from jaclang.byllm.lib { Model }

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}

sem MessageAnalysis.title = "A short, specific title naming the actual topic or issue, 5 words or fewer.";
sem MessageAnalysis.bullets = "Three key points, each a specific detail from the message, not generic summary.";
sem MessageAnalysis.tone = "The emotional tone: POSITIVE if customer sounds happy, NEGATIVE if frustrated/upset, NEUTRAL if purely factual.";

glob llm = Model(model_name="gpt-4o-mini");

def analyze_text(text: str) -> MessageAnalysis by llm(temperature=0.2);
sem analyze_text = "Analyze a customer message to extract title, key points, and emotional tone.";
sem analyze_text.text = "The full customer message text.";

node Message {
    has text: str;
    has title: str;
    has bullets: list[str];
    has tone: str;
    has from_user: str;
    has created_at: int;
}

def:protect add_message(text: str, username: str) -> Message | None {
    if not text.strip() { return None; }
    analysis: MessageAnalysis = analyze_text(text.strip());
    msg = Message(
        text=text.strip(),
        title=analysis.title,
        bullets=analysis.bullets,
        tone=analysis.tone.name.lower(),
        from_user=username,
        created_at=0
    );
    return root ++> msg;
}

def:protect list_own_messages -> list[Message] {
    return [root -->][?:Message];
}

def:protect share_message(message_id: str, recipient_username: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            if recipient_username.strip() == "" { return False; }
            return True;
        }
    }
    return False;
}

walker:protect ListAllMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}
