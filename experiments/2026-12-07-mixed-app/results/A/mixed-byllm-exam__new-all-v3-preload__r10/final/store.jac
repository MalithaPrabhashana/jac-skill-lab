import from jaclang.byllm.lib { OutputConversionError, MockLLM }

node Message {
    has text: str,
        title: str,
        key_points: list[str],
        sentiment: str,
        owner: str,
        created_at: float;
}

edge SharedWith: Message --> User {}
node User { has username: str; }

obj MessageAnalysis {
    has title: str,
        key_points: list[str],
        sentiment: str;
}

sem MessageAnalysis.title = "Short title for the message, under 10 words.";
sem MessageAnalysis.key_points = "List of 2-3 key points from the message, as strings.";
sem MessageAnalysis.sentiment = "One of: 'positive', 'negative', or 'neutral'.";

glob llm = MockLLM(outputs=[
    MessageAnalysis(title="Sample Analysis", key_points=["Point 1", "Point 2"], sentiment="positive")
    for _ in range(100)
]);

def analyze_message(text: str) -> MessageAnalysis by llm();
sem analyze_message = "Analyze a customer message: extract a short title (under 10 words), 2-3 key points, and sentiment.";
sem analyze_message.text = "The customer message text to analyze.";

async def:pub add_message(text: str, username: str) -> Message | None {
    if not text.strip() { return None; }

    analysis = await analyze_message(text);
    if analysis is None { return None; }

    msg = root ++> Message(
        text=text,
        title=analysis.title,
        key_points=analysis.key_points,
        sentiment=analysis.sentiment,
        owner=username,
        created_at=0.0
    );
    return msg;
}

def:pub list_my_messages(username: str) -> list[Message] {
    msgs: list[Message] = [root -->][?:Message];
    owned: list[Message] = [];
    for m in msgs {
        if m.owner == username {
            owned.append(m);
        }
    }
    return sorted(owned, key=lambda (m: Message) -> float { -m.created_at; });
}

def:pub list_shared_with_me(username: str) -> list[Message] {
    users: list[User] = [root -->][?:User];
    target: User | None = None;
    for u in users {
        if u.username == username {
            target = u;
            break;
        }
    }
    if target is None { return []; }
    shared: list[Message] = [target <-:SharedWith:<-];
    return sorted(shared, key=lambda (m: Message) -> float { -m.created_at; });
}

def:pub list_all_messages(username: str) -> list[Message] {
    my_msgs = list_my_messages(username);
    shared_msgs = list_shared_with_me(username);
    seen: dict[str, bool] = {};
    result: list[Message] = [];
    for msg in my_msgs + shared_msgs {
        msg_id = jid(msg);
        if msg_id not in seen {
            result.append(msg);
            seen[msg_id] = True;
        }
    }
    return result;
}

def:pub share_message(msg_id: str, owner_username: str, target_username: str) -> bool {
    msgs: list[Message] = [root -->][?:Message];
    for msg in msgs {
        if jid(msg) == msg_id and msg.owner == owner_username {
            users: list[User] = [root -->][?:User];
            target_user: User | None = None;
            for u in users {
                if u.username == target_username {
                    target_user = u;
                    break;
                }
            }
            if target_user is None {
                target_user = root ++> User(username=target_username);
            }
            msg +>:SharedWith:+> target_user;
            return True;
        }
    }
    return False;
}

def:pub remove_message(msg_id: str, owner_username: str) -> bool {
    msgs: list[Message] = [root -->][?:Message];
    for msg in msgs {
        if jid(msg) == msg_id and msg.owner == owner_username {
            del msg;
            return True;
        }
    }
    return False;
}
