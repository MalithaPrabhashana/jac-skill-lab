import from jaclang.byllm.lib { Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj MessageAnalysis {
    has title: str;
    has key_points: list[str];
    has sentiment: Sentiment;
}

node Message {
    has text: str;
    has analysis: MessageAnalysis;
    has created_by: str;
    has shared_with: list[str] = [];
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze_message(text: str) -> MessageAnalysis by llm();
sem analyze_message = "Analyze a customer message to extract a title, key points, and sentiment.";
sem analyze_message.text = "The customer message text to analyze.";
sem MessageAnalysis.title = "A short title (5-10 words max).";
sem MessageAnalysis.key_points = "List of 2-3 key points from the message.";
sem MessageAnalysis.sentiment = "The sentiment: POSITIVE, NEGATIVE, or NEUTRAL.";

def:pub add_message(text: str, username: str) -> Message | None {
    if not text.strip() { return None; }
    analysis: MessageAnalysis | None = None;
    analysis = analyze_message(text);
    if analysis is None { return None; }
    msg = root ++> Message(text=text.strip(), analysis=analysis, created_by=username);
    return msg;
}

def:pub list_messages(username: str) -> list[Message] {
    messages: list[Message] = [];
    for msg in [root -->][?:Message] {
        if msg.created_by == username or username in msg.shared_with {
            messages.append(msg);
        }
    }
    return messages;
}

def:pub share_message(message_id: str, target_username: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            if target_username not in msg.shared_with {
                msg.shared_with.append(target_username);
            }
            return True;
        }
    }
    return False;
}

def:pub remove_message(message_id: str) -> bool {
    for msg in [root -->][?:Message] {
        if jid(msg) == message_id {
            del msg;
            return True;
        }
    }
    return False;
}

walker:pub GetMessage {
    has message_id: str;
    has result: Message | None = None;

    can start with Root entry { visit [-->][?:Message]; }
    can each with Message entry {
        if jid(here) == self.message_id {
            self.result = here;
            skip;
        }
    }
}
