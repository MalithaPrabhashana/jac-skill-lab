import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

node Question {
    has user_id: str,
        text: str,
        answer: str = "",
        created_at: float = 0.0;
}

glob reply_llm = Model(model_name="gpt-4o-mini");

def generate_reply(question: str) -> str by reply_llm();

def:pub add_question(user_id: str, text: str) -> dict[str, str] {
    if not text.strip() { return {}; }
    q = Question(user_id=user_id, text=text.strip(), created_at=time.time());
    root ++> q;
    return { "id": jid(q), "text": q.text };
}

def:pub list_questions(user_id: str) -> dict[str, any] {
    qs: list[dict[str, str]] = [];
    for q in [root -->][?:Question] {
        if q.user_id == user_id {
            qs.append({
                "id": jid(q),
                "text": q.text,
                "answer": q.answer
            });
        }
    }
    return { "questions": qs };
}

def:pub find_question(q_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == q_id {
            return q;
        }
    }
    return None;
}

def:pub ask(q_id: str, question: str) -> None {
    q = find_question(q_id);
    if q is None { return; }

    def stream -> Generator[str, None, None] {
        full = generate_reply(question);
        for w in full.split(" ") {
            time.sleep(0.05);
            yield w + " ";
        }
    }
    report stream();
}

def:pub save_answer(q_id: str, answer: str) -> dict[str, bool] {
    q = find_question(q_id);
    if q is None { return { "success": False }; }
    q.answer = answer;
    return { "success": True };
}
