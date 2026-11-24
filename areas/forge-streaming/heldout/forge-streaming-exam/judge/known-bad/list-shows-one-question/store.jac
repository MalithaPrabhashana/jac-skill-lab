"""Questions on the user's root; each holds the question text and the answer built so far."""

node Question {
    has text: str,
        answer: str = "",
        done: bool = False;
}

obj QuestionSummary {
    has id: str = "",
        text: str = "";
}

obj QuestionView {
    has id: str = "",
        text: str = "",
        answer: str = "",
        done: bool = False;
}

def find_question(question_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            return q;
        }
    }
    return None;
}

def:protect ask_question(text: str) -> str | None {
    clean = text.strip();
    if clean == "" {
        return None;
    }
    made = root ++> Question(text=clean);
    return jid(made);
}

def:protect list_questions -> list[QuestionSummary] {
    qs = [QuestionSummary(id=jid(q), text=q.text) for q in [root -->][?:Question]];
    return qs[-1:];
}

def:protect get_question(question_id: str) -> QuestionView | None {
    q = find_question(question_id);
    if q is None {
        return None;
    }
    return QuestionView(id=question_id, text=q.text, answer=q.answer, done=q.done);
}

def:protect save_answer(question_id: str, answer: str, done: bool) -> bool {
    q = find_question(question_id);
    if q is None {
        return False;
    }
    q.answer = answer;
    q.done = done;
    return True;
}
