import from jaclang.byllm.lib { Model }

node Question {
    has text: str,
        answer: str = "";
}

glob reply_llm = Model(model_name="gpt-4o-mini");

def:protect generate_answer(question: str) -> str by reply_llm();

def:protect add_question(text: str) -> Question | None {
    if not text.strip() { return None; }
    return root ++> Question(text=text.strip());
}

def:protect list_questions -> list[Question] {
    return [root -->][?:Question];
}

def:protect get_question(id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == id {
            return q;
        }
    }
    return None;
}

def:protect save_answer(question_id: str, answer: str) -> bool {
    q = get_question(question_id);
    if q is None { return False; }
    q.answer = answer;
    return True;
}

def:protect generate_and_save_answer(question_id: str, question_text: str) -> str {
    answer = generate_answer(question_text);
    save_answer(question_id, answer);
    return answer;
}
