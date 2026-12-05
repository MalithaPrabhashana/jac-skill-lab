import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

node Question {
    has question_text: str,
        timestamp: int,
        answer: str = "",
        status: str = "done";
}

glob reply_llm = Model(model_name="gpt-4o-mini");

def generate_reply(question: str) -> str by reply_llm();

def:protect add_question(question_text: str) -> Question | None {
    if not question_text.strip() { return None; }
    ts = int(time.time() * 1000);
    return root ++> Question(question_text=question_text.strip(), timestamp=ts);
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

def:protect save_answer(question_id: str, answer: str) -> bool {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            q.answer = answer;
            return True;
        }
    }
    return False;
}

def:protect ask_stream(question_id: str) -> None {
    q = get_question(question_id);
    if q is None { return; }

    q.status = "asking";

    def stream -> Generator[str, None, None] {
        full = generate_reply(q.question_text);
        for w in full.split(" ") {
            time.sleep(0.05);
            yield w + " ";
        }
    }
    report stream();
}
