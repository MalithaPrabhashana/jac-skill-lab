node Question {
    has question: str;
    has created_at: str;
    has answer: str = "";
}

def:pub app(children: any) -> JsxElement {
    return <>
        <link rel="stylesheet" href="/style.css"/>
        {children}
    </>;
}

walker:protect ListQuestions {
    has reports: list[Question] = [];
    can start with Root entry {
        visit [-->][?:Question];
    }
    can each with Question entry {
        report here;
    }
}

def:protect get_history -> list[dict[str, any]] {
    has results: list[dict[str, any]] = [];
    lq = ListQuestions();
    root spawn lq;
    for q in lq.reports {
        results.append({
            "question": q.question,
            "answer": q.answer,
            "created_at": q.created_at
        });
    }
    return results;
}

def:protect add_question(question: str) {
    root ++> Question(question=question, created_at="", answer="");
}

def:protect stream_answer(question: str) -> str {
    return f"This is a sample response to your question: '{question}'. Try asking another question to see it in your history!";
}
