node Question {
    has text: str,
        answer: str = "";
}

def:protect add_question(text: str) -> Question {
    return root ++> Question(text=text.strip());
}

def:protect get_questions -> list[Question] {
    return [root -->][?:Question];
}

def:protect get_question(qid: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == qid {
            return q;
        }
    }
    return None;
}

def:protect update_answer(qid: str, answer: str) {
    for q in [root -->][?:Question] {
        if jid(q) == qid {
            q.answer = answer;
            return;
        }
    }
}

def:protect get_answer(question: str) -> str by llm();
sem get_answer = "Answer the student's question clearly and concisely.";
sem get_answer.question = "The student's question to answer.";
