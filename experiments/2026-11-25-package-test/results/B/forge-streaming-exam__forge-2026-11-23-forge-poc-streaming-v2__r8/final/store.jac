import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

glob reply_llm = Model(model_name="gpt-4o-mini");

node Question {
    has text: str,
        answer: str = "",
        created: str = "";
}

def:pub format_time -> str {
    import datetime;
    return datetime.datetime.now().strftime("%Y-%m-%d %H:%M");
}

def:protect add_question(text: str) -> Question | None {
    if not text.strip() { return None; }
    q = root ++> Question(text=text.strip(), created=format_time());
    return q;
}

def:protect list_questions -> list[Question] {
    return [root -->][?:Question];
}

def:protect get_question(q_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == q_id {
            return q;
        }
    }
    return None;
}

def generate_answer(question: str) -> str by reply_llm();

def:protect ask(q_id: str, question: str) -> None {
    q = get_question(q_id);
    if q is None { return; }

    def stream -> Generator[str, None, None] {
        full = generate_answer(question);
        for w in full.split(" ") {
            time.sleep(0.05);
            yield w + " ";
        }
    }
    report stream();
}

def:protect save_answer(q_id: str, answer: str) -> bool {
    q = get_question(q_id);
    if q is None { return False; }
    q.answer = answer;
    return True;
}
