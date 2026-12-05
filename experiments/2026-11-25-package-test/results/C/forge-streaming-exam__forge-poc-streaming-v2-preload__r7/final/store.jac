import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

node Question {
    has text: str,
        answer: str = "",
        created_at: int = 0;
}

glob ask_llm = Model(model_name="gpt-4o-mini");

def:pub add_question(text: str) -> Question | None {
    if not text.strip() { return None; }
    q = root ++> Question(text=text.strip(), created_at=int(time.time()));
    return q;
}

def:pub list_questions -> list[Question] {
    return sorted([root -->][?:Question], key=lambda (q: Question) -> int { return -q.created_at; });
}

def:pub get_question(qid: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == qid { return q; }
    }
    return None;
}

def:pub update_answer(qid: str, answer: str) -> bool {
    q = get_question(qid);
    if q is None { return False; }
    q.answer = answer;
    return True;
}

def generate_answer(question: str) -> str by ask_llm();

sem generate_answer = "Answer the user's study question clearly and concisely.";
sem generate_answer.question = "The study question to answer.";

def:pub generate_and_save_answer(qid: str) -> str {
    q = get_question(qid);
    if q is None { return ""; }
    answer = generate_answer(q.text);
    q.answer = answer;
    return answer;
}
