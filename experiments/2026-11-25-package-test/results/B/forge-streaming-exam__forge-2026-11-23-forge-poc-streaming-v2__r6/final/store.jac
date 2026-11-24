import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

glob ai = Model(model_name="gpt-4o-mini");

node Question {
    has user: str,
        question_text: str,
        answer_text: str = "",
        created_at: float = 0.0;
}

def generate_answer(question: str) -> str by ai();

def:pub create_question(user_id: str, question: str) -> Question | None {
    if not question.strip() { return None; }
    q = Question(
        user=user_id,
        question_text=question.strip(),
        created_at=time.time()
    );
    root ++> q;
    return q;
}

def:pub get_user_questions(user_id: str) -> list[Question] {
    return [
        q for q in [root -->][?:Question]
        if q.user == user_id
    ];
}

def:pub get_question(user_id: str, question_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if q.user == user_id and jid(q) == question_id {
            return q;
        }
    }
    return None;
}

def:pub answer_question(user_id: str, question_id: str) -> None {
    q = get_question(user_id, question_id);
    if q is None { return; }

    def stream -> Generator[str, None, None] {
        full = generate_answer(q.question_text);
        for w in full.split(" ") {
            time.sleep(0.03);
            yield w + " ";
        }
    }
    report stream();
}

def:pub save_answer(user_id: str, question_id: str, answer: str) -> bool {
    q = get_question(user_id, question_id);
    if q is None { return False; }
    q.answer_text = answer.strip();
    return True;
}
