import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

glob study_llm = Model(model_name="gpt-4o-mini");

node Question {
    has title: str;
    has answer: str = "";
    has created_at: float = 0.0;
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}

def:protect add_question(title: str) -> Question {
    q = Question(title=title, created_at=time.time());
    root ++> q;
    return q;
}

def:protect get_questions -> list[any] {
    result: list[any] = [];
    for q in root[?:Question] {
        result.append(q);
    }
    return result;
}

def:priv generate_answer(question: str) -> str by study_llm();

def:protect ask_streaming(question_title: str) -> None {
    q: Question | None = None;
    for child in root[?:Question] {
        if child.title == question_title {
            q = child;
            break;
        }
    }

    if q is None { return; }

    def stream -> Generator[str, None, None] {
        full = generate_answer(question_title);
        for w in full.split(" ") {
            time.sleep(0.03);
            yield w + " ";
        }
    }
    report stream();
}

def:protect save_answer(question_title: str, answer: str) {
    for child in root[?:Question] {
        if child.title == question_title {
            child.answer = answer;
            break;
        }
    }
}
