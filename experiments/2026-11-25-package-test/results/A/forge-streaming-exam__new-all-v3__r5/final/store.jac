node Question {
    has query: str = "",
        answer: str = "",
        created_at: float = 0.0;
}

def:protect add_question(query: str) -> Question {
    return root ++> Question(query=query, created_at=1.0);
}

def:protect get_questions -> list[Question] {
    return [root -->][?:Question];
}

def:protect update_question(question_id: str, answer: str) -> bool {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            q.answer = answer;
            return True;
        }
    }
    return False;
}

def:protect get_question(question_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            return q;
        }
    }
    return None;
}

def:pub stream_answer(question_id: str, query: str) -> str {
    result: str = "Response about your question - " + query + ". You can ask follow-up questions in the history to explore topics further.";
    return result;
}
