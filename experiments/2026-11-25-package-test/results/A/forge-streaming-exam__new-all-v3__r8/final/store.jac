node Question {
    has text: str,
        answer: str = "",
        created_at: float = 0.0;
}

def:protect add_question(text: str) -> Question {
    return root ++> Question(text=text, created_at=0.0);
}

def:protect save_answer(q_id: str, answer: str) -> bool {
    for q in [root -->][?:Question] {
        if jid(q) == q_id {
            q.answer = answer;
            return True;
        }
    }
    return False;
}

walker:protect ListQuestions {
    has reports: list[Question] = [];

    can start with Root entry { visit [-->][?:Question]; }
    can each with Question entry { report here; }
}

def:protect get_question(q_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == q_id {
            return q;
        }
    }
    return None;
}
