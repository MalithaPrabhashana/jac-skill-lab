node Question {
    has title: str;
    has created_at: int;
}

node Answer {
    has text: str;
}

edge Answers: Question --> Answer {}

def:protect add_question(title: str) -> Question {
    q = Question(title=title, created_at=__import__("time").time() as int);
    root ++> q;
    return q;
}

walker:protect ListQuestions {
    has questions: list[Question] = [];
    can start with Root entry {
        visit [here -->][?:Question];
    }
    can each with Question entry {
        self.questions.append(here);
    }
}

def:protect get_questions() -> list[Question] {
    w = ListQuestions();
    root spawn w;
    return sorted(w.questions, key=lambda (q: Question) -> int { return -q.created_at; });
}

def:protect ask_question(question_text: str) -> str by llm();
sem ask_question = "Answer the user's study question clearly and concisely.";
sem ask_question.question_text = "The student's question to answer.";
