import time;
import from jaclang.byllm.lib { Model }

obj TriageResult {
    has title: str;
    has key_points: list[str];
    has sentiment: str;
}

node Message {
    has original_text: str;
    has title: str;
    has key_points: list[str];
    has sentiment: str;
    has created_at: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def:protect triage(text: str) -> TriageResult by llm();
sem triage = "Analyze a guest message about a vacation rental. Return a short 1-line title, 2-3 key points as a list, and sentiment (positive, negative, or neutral only).";
sem triage.text = "The guest's message text.";

def:protect save_message(text: str, title: str, key_points: list[str], sentiment: str) -> Message {
    return root ++> Message(
        original_text=text,
        title=title,
        key_points=key_points,
        sentiment=sentiment,
        created_at=int(time.time())
    );
}

walker:protect GetMessages {
    has reports: list[Message] = [];
    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry { report here; }
}

def:protect delete_message(msg_id: str) -> bool {
    for m in [root -->][?:Message] {
        if jid(m) == msg_id {
            del m;
            return True;
        }
    }
    return False;
}
