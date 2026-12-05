import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

node Question {
    has text: str;
    has answer: str = "";
    has created_at: int = 0;
}

glob reply_llm = Model(model_name="gpt-4o-mini");

def generate_reply(question: str) -> str by reply_llm();
sem generate_reply = "Answer the user's question clearly and concisely.";
sem generate_reply.question = "The user's question.";

def:protect ask(question: str) -> Question {
    q = root ++> Question(text=question.strip(), created_at=int(time.time()));
    return q;
}

def:pub get_answer(question_id: str) -> str {
    q = find_question(question_id);
    if q is None { return ""; }
    if q.answer {
        return q.answer;
    }
    full = generate_reply(q.text);
    q.answer = full;
    return full;
}


def:protect list_questions -> list[Question] {
    qs = [root -->][?:Question];
    return sorted(qs, key=lambda (q: Question) -> int { return -q.created_at; });
}

def:protect get_question(question_id: str) -> Question | None {
    return find_question(question_id);
}

def find_question(question_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == question_id { return q; }
    }
    return None;
}
