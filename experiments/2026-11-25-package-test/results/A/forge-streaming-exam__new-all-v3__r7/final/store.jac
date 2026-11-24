node Question {
    has question_text: str,
        answer_text: str = "",
        created_at: str = "",
        is_streaming: bool = False;
}

def:protect add_question(question_text: str) -> Question | None {
    if not question_text.strip() { return None; }
    datetime = __import__("datetime").datetime;
    q = root ++> Question(
        question_text=question_text.strip(),
        created_at=str(datetime.now())
    );
    return q;
}

def:protect get_questions -> list[Question] {
    return [root -->][?:Question];
}

def:protect get_question(question_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == question_id { return q; }
    }
    return None;
}

def:protect update_answer(question_id: str, answer: str) -> bool {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            q.answer_text = answer;
            q.is_streaming = False;
            return True;
        }
    }
    return False;
}

def:protect set_streaming(question_id: str, streaming: bool) -> bool {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            q.is_streaming = streaming;
            return True;
        }
    }
    return False;
}
