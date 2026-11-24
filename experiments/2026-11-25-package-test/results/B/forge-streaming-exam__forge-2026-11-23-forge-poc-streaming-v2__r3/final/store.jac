import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

glob reply_llm = Model(model_name="gpt-4o-mini");

node Question {
    has text: str,
        answer_text: str = "",
        created_at: float = 0.0;
}

def generate_answer(question: str) -> str by reply_llm();

def:protect add_question(text: str) -> Question | None {
    if not text.strip() { return None; }
    q = root ++> Question(text=text.strip(), created_at=time.time());
    return q;
}

def:protect list_questions -> list[Question] {
    return [root -->][?:Question];
}

def:protect get_question(question_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            return q;
        }
    }
    return None;
}

def:protect ask_streaming(question_id: str, question_text: str) -> None {
    q = get_question(question_id);
    if q is None { return; }

    def stream -> Generator[str, None, None] {
        full = generate_answer(question_text);
        for w in full.split(" ") {
            time.sleep(0.03);
            yield w + " ";
        }
    }
    report stream();
}

def:protect save_answer(question_id: str, answer_text: str) -> bool {
    q = get_question(question_id);
    if q is None { return False; }
    q.answer_text = answer_text;
    return True;
}
