import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

node Chat {
    has question: str,
        answer: str = "",
        created_at: int = 0;
}

glob reply_llm = Model(model_name="gpt-4o-mini");

def:pub generate_reply(question: str) -> str by reply_llm();
sem generate_reply = "Answer the question clearly and concisely.";
sem generate_reply.question = "The user's question.";

def:protect create_chat(question: str) -> Chat {
    created_at: int = int(time.time());
    return root ++> Chat(question=question, created_at=created_at);
}

def:protect list_chats -> list[Chat] {
    chats: list[Chat] = [root -->][?:Chat];
    return sorted(chats, key=lambda (c: Chat) -> int { return -c.created_at; });
}

def:protect get_chat(chat_id: str) -> Chat | None {
    for c in [root -->][?:Chat] {
        if jid(c) == chat_id {
            return c;
        }
    }
    return None;
}

def:protect stream_answer(chat_id: str, question: str) {
    if not chat_id or not question {
        return;
    }
    def stream -> Generator[str, None, None] {
        full = generate_reply(question);
        for w in full.split(" ") {
            time.sleep(0.05);
            yield w + " ";
        }
    }
    report stream();
}

def:protect save_answer(chat_id: str, answer: str) -> bool {
    c: Chat | None = None;
    c = get_chat(chat_id);
    if c is None {
        return False;
    }
    c.answer = answer;
    return True;
}
