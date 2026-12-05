node Root {
}

node Question {
    has text: str;
    has answer: str = "";
    has createdAt: int = 0;
}

def:protect add_question(text: str) -> dict[str, any] {
    q = root ++> Question(text=text, answer="", createdAt=0);
    return {
        "id": 0,
        "text": q.text,
        "answer": "",
        "createdAt": q.createdAt
    };
}

def:protect get_questions() -> list[dict[str, any]] {
    return [];
}

def:protect get_answer(question: str) -> str {
    return call_openai_api(question);
}

def call_openai_api(text: str) -> str {
    return "This is a demo answer about: " + text + "\n\nIn a real implementation, this would call the OpenAI API with gpt-4o-mini model.";
}

def:protect save_answer(question_id: int, answer: str) {
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
