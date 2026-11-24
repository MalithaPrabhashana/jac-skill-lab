import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

glob ai_model = Model(model_name="gpt-4o-mini");

def generate_answer(question: str) -> str by ai_model();

def:pub ask(user_id: str, question_id: str, question_text: str) -> None {
    q = get_question(user_id, question_id);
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

node User {
    has user_id: str;
}

node Question {
    has text: str,
        timestamp: float,
        answer: str = "";
}

def:pub get_or_create_user(user_id: str) -> User {
    for u in [root -->][?:User] {
        if u.user_id == user_id {
            return u;
        }
    }
    return root ++> User(user_id=user_id);
}

def:pub add_question(user_id: str, question_text: str) -> Question | None {
    if not question_text.strip() { return None; }
    user = get_or_create_user(user_id);
    q = user ++> Question(text=question_text.strip(), timestamp=time.time());
    return q;
}

def:pub list_questions(user_id: str) -> list[Question] {
    for u in [root -->][?:User] {
        if u.user_id == user_id {
            return [u -->][?:Question];
        }
    }
    return [];
}

def:pub get_question(user_id: str, question_id: str) -> Question | None {
    for q in list_questions(user_id) {
        if jid(q) == question_id {
            return q;
        }
    }
    return None;
}

def:pub save_answer(user_id: str, question_id: str, answer_text: str) -> bool {
    q = get_question(user_id, question_id);
    if q is None { return False; }
    q.answer = answer_text;
    return True;
}
