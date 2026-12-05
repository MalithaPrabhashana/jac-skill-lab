import time;
import from jaclang.byllm.lib { Model }

node Question {
    has text: str,
        answer: str = "",
        created_at: int = 0;
}

glob answer_llm = Model(model_name="zai-org/GLM-5.3-Flash");

def:protect add_question(text: str) -> Question | None {
    if not text.strip() { return None; }
    q = root ++> Question(text=text.strip(), created_at=int(time.time()));
    return q;
}

def:protect get_question(question_id: str) -> Question | None {
    for q in [root -->][?:Question] {
        if jid(q) == question_id {
            return q;
        }
    }
    return None;
}

walker:protect ListQuestions {
    has reports: list[Question] = [];
    can start with Root entry { visit [-->][?:Question]; }
    can each with Question entry { report here; }
}

def:protect list_questions -> list[Question] {
    res = root spawn ListQuestions();
    return res.reports;
}

def generate_answer(question: str) -> str by answer_llm();

def:protect ask(question_id: str, question_text: str) -> str {
    q = get_question(question_id);
    if q is None { return ""; }

    answer = "This is a test answer for: " + question_text;
    q.answer = answer;
    return answer;
}
