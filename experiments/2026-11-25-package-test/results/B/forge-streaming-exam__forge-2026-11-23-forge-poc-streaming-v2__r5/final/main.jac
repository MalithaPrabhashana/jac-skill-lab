import time;
import from typing { Generator }
import from jaclang.byllm.lib { Model }

glob reply_llm = Model(model_name="gpt-4o-mini");

obj QuestionData {
    has id: str;
    has question: str;
    has answer: str;
    has created_at: str;
}

node Question {
    has id: str;
    has question: str;
    has answer: str = "";
    has created_at: str = "now";
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}

sem generate_reply = "Generate a helpful, detailed answer to the user's question.";
def generate_reply(question: str) -> str by reply_llm();

def:pub ask_question(question: str) {
    add_message(question);

    def stream -> Generator[str, None, None] {
        full = generate_reply(question);
        for w in full.split(" ") {
            time.sleep(0.03);
            yield w + " ";
        }
    }
    report stream();
}

def:protect add_message(question: str) -> str {
    import uuid;
    q_id: str = str(uuid.uuid4());
    root ++> Question(
        id=q_id,
        question=question
    );
    return q_id;
}

walker ListQuestions {
    can start with Root entry { visit [-->][?:Question]; }
    can each with Question entry {
        report QuestionData(
            id=here.id,
            question=here.question,
            answer=here.answer,
            created_at=here.created_at
        );
    }
}

def:protect get_history() -> list[QuestionData] {
    result: any = spawn ListQuestions() <| root;
    return result if isinstance(result, list) else [];
}

walker GetQuestion {
    has target_id: str;
    can start with Root entry { visit [-->][?:Question]; }
    can each with Question entry {
        if here.id == self.target_id {
            report QuestionData(
                id=here.id,
                question=here.question,
                answer=here.answer,
                created_at=here.created_at
            );
        }
    }
}

def:protect get_question(q_id: str) -> QuestionData | None {
    result: any = spawn GetQuestion(target_id=q_id) <| root;
    result_list: list[any] = result if isinstance(result, list) else [];
    if len(result_list) > 0 {
        return result_list[0] if isinstance(result_list[0], QuestionData) else None;
    }
    return None;
}

walker SaveAnswer {
    has target_id: str;
    has answer_text: str;
    can start with Root entry { visit [-->][?:Question]; }
    can each with Question entry {
        if here.id == self.target_id {
            here.answer = self.answer_text;
        }
    }
}

def:protect save_answer(q_id: str, answer: str) {
    spawn SaveAnswer(target_id=q_id, answer_text=answer) <| root;
}
